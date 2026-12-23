#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Infineon AURIX TC3xx（VS Code + TriCore GCC）一键部署脚本（Windows，Python 3.8+，仅用标准库）。

用法：
    python deploy/deploy.py
    python deploy/deploy.py --target <TARGET>
    python deploy/deploy.py --target <TARGET> --das-installer <TAS_V8_5_0_SETUP.exe 路径>
    python deploy/deploy.py --target <TARGET> --no-vscode --skip-build

省略 --target 时，默认把仓库所在目录作为部署目标目录。
<TARGET> 是由用户提供的纯英文路径（例如 D:\\AURIX_VSCode）。
脚本根据自身位置定位仓库目录、工程和 GUI，不依赖当前工作目录，也不含任何个人路径。

脚本会做：
  1. 校验目标路径（必须纯英文/ASCII，不能含中文）
  2. 把仓库里的工程模板和 GUI 放到目标目录（若仓库本身就在目标目录则不复制）
  3. 安装 Infineon TAS/DAS 到 <target>\\DAS（需要管理员权限；找不到安装包会提示下载）
  4. 下载并解压 TriCore GCC 13.4.1 到 <target>\\tricore-gcc-13.4.1
  5. 把工具链 bin 加入当前用户 PATH（写 HKCU，不用 setx）
  6. 安装 VS Code 扩展 fabtrie.aurix-debugger（有 code 命令时）
  7. 用 TriCore GCC 全量编译一次示例工程做自检
输出：<target>\\deploy_state.json；退出码 0=全部成功，2=缺 DAS 安装包（其余已完成），1=失败。
"""
import argparse
import ctypes
import glob
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.request
import zipfile
from pathlib import Path

TOOLCHAIN_VERSION = "13.4.1"
TOOLCHAIN_DIR = f"tricore-gcc-{TOOLCHAIN_VERSION}"
TOOLCHAIN_URL = (
    "https://github.com/RT-Thread/toolchains-ci/releases/download/v1.12/"
    "tricore-gcc-13.4.1-windows-x86_64.zip"
)
TOOLCHAIN_ZIP_NAME = "tricore-gcc-13.4.1-windows-x86_64.zip"
TOOLCHAIN_ZIP_SIZE = 489247241
DAS_INFO_URL = "https://softwaretools.infineon.com/tools/com.ifx.tb.tool.infineontoolaccesssockettas"
EXT_ID = "fabtrie.aurix-debugger"


def log(msg=""):
    print(msg, flush=True)


def fail(msg, code=1):
    log("\n[错误] " + msg)
    sys.exit(code)


def check_ascii_path(path_str):
    bad = [c for c in path_str if ord(c) > 127]
    if bad:
        return False
    return True


def find_code_cli():
    w = shutil.which("code") or shutil.which("code.cmd")
    if w:
        return w
    if os.name == "nt":
        cands = []
        local = os.environ.get("LOCALAPPDATA")
        if local:
            cands.append(Path(local) / "Programs" / "Microsoft VS Code" / "bin" / "code.cmd")
        for pf in (os.environ.get("ProgramFiles"), os.environ.get("ProgramFiles(x86)")):
            if pf:
                cands.append(Path(pf) / "Microsoft VS Code" / "bin" / "code.cmd")
        for c in cands:
            if c.exists():
                return str(c)
    return None


def find_extension_dir():
    home = Path(os.environ.get("USERPROFILE", str(Path.home())))
    for sub in (".vscode", ".vscode-insiders"):
        found = sorted(glob.glob(str(home / sub / "extensions" / f"{EXT_ID}-*")), reverse=True)
        if found:
            return found[0]
    return None


def download_file(url, dest, expected_size=None, label="文件"):
    dest = Path(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    part = dest.with_suffix(dest.suffix + ".part")
    if dest.exists() and (expected_size is None or dest.stat().st_size == expected_size):
        log(f"  已存在 {dest.name}，跳过下载")
        return
    resume_from = part.stat().st_size if part.exists() else 0
    headers = {"User-Agent": "Mozilla/5.0 InfineonDeploy/1.0"}
    if resume_from:
        headers["Range"] = f"bytes={resume_from}-"
    req = urllib.request.Request(url, headers=headers)
    log(f"  下载 {label}: {url}")
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            status = getattr(r, "status", 200)
            total = None
            cl = r.headers.get("Content-Length")
            if cl and cl.isdigit():
                total = int(cl) + (resume_from if status == 206 else 0)
            mode = "ab" if status == 206 and resume_from else "wb"
            done = resume_from if mode == "ab" else 0
            last_report = 0
            with open(part, mode) as f:
                while True:
                    chunk = r.read(1024 * 1024)
                    if not chunk:
                        break
                    f.write(chunk)
                    done += len(chunk)
                    if done - last_report >= 20 * 1024 * 1024:
                        last_report = done
                        if total:
                            log(f"    {done/1048576:.1f} / {total/1048576:.1f} MB ({done*100/total:.0f}%)")
                        else:
                            log(f"    {done/1048576:.1f} MB")
    except Exception as e:
        fail(f"下载失败: {e}\n  可手动下载 {url}\n  保存到 {dest} 后重新运行本脚本。")
    if expected_size and part.stat().st_size != expected_size:
        size = part.stat().st_size
        if size < expected_size:
            fail(f"下载不完整：{part.stat().st_size} / {expected_size} 字节。可重新运行脚本续传。")
        log(f"  [警告] 文件大小 {size} 与预期 {expected_size} 不同，继续校验 zip 是否完整")
    if dest.exists():
        dest.unlink()
    part.rename(dest)
    log(f"  下载完成: {dest.name} ({dest.stat().st_size} 字节)")


def read_user_path():
    import winreg
    try:
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment", 0, winreg.KEY_READ) as k:
            val, typ = winreg.QueryValueEx(k, "Path")
            return val, typ
    except FileNotFoundError:
        return "", winreg.REG_EXPAND_SZ


def write_user_path(new_val, typ):
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment", 0, winreg.KEY_SET_VALUE) as k:
        winreg.SetValueEx(k, "Path", 0, typ, new_val)
    try:
        HWND_BROADCAST = 0xFFFF
        WM_SETTINGCHANGE = 0x001A
        res = ctypes.c_ulong()
        ctypes.windll.user32.SendMessageTimeoutW(
            HWND_BROADCAST, WM_SETTINGCHANGE, 0, "Environment", 0x0002, 5000, ctypes.byref(res))
    except Exception:
        pass


def add_to_user_path(dirs):
    if os.name != "nt":
        log("  [提示] 非 Windows 系统，跳过 PATH 设置")
        return
    import winreg
    cur, typ = read_user_path()
    parts = [p for p in cur.split(";") if p]
    added = []
    for d in dirs:
        d = str(Path(d).resolve())
        if not any(p.lower().rstrip("\\/") == d.lower().rstrip("\\/") for p in parts):
            parts.append(d)
            added.append(d)
    if added:
        write_user_path(";".join(parts), typ or winreg.REG_EXPAND_SZ)
        log("  已加入当前用户 PATH（新开终端 / 重启 VS Code 后生效）:")
        for d in added:
            log("    + " + d)
    else:
        log("  工具链已在当前用户 PATH 中")


def get_gcc_version(gcc_exe):
    try:
        r = subprocess.run([str(gcc_exe), "--version"], capture_output=True, text=True,
                           encoding="utf-8", errors="ignore", timeout=20)
        if r.returncode == 0:
            return r.stdout.splitlines()[0].strip()
    except Exception:
        pass
    return None


def copy_tree_if_needed(src, dst):
    src, dst = Path(src), Path(dst)
    if not src.exists():
        return
    if dst.exists():
        log(f"  {dst} 已存在，保留现有内容")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(src, dst, ignore=shutil.ignore_patterns("__pycache__", "*.pyc", "build"))
    log(f"  已复制 {src.name} -> {dst}")


def find_das_installer(target, explicit):
    cands = []
    if explicit:
        cands.append(Path(explicit))
    for p in [target / "TAS_V8_5_0_SETUP.exe", target / "TAS_V8_5_0_SETUP.exe".lower()]:
        cands.append(p)
    for pat in ["TAS*_SETUP.exe", "DAS*_SETUP.exe", "TAS*.exe"]:
        cands += [Path(x) for x in glob.glob(str(target / pat))]
        cands += [Path(x) for x in glob.glob(str(target / "deploy" / pat))]
        cands += [Path(x) for x in glob.glob(str(Path.home() / "Downloads" / pat))]
    seen = set()
    for c in cands:
        try:
            key = str(c.resolve()).lower()
        except Exception:
            continue
        if key in seen:
            continue
        seen.add(key)
        if c.exists() and c.is_file() and c.stat().st_size > 20 * 1024 * 1024:
            return c
    return None


def find_existing_das(target):
    """Return (das_dir, source) for an existing TAS/DAS install, else (None, None)."""
    cands = [(target / "DAS", "target/DAS")]
    env_dir = os.environ.get("TAS_INSTALL_DIR")
    if env_dir:
        cands.append((Path(env_dir), "环境变量 TAS_INSTALL_DIR"))
    if os.name == "nt":
        try:
            import winreg
            for root, label in ((winreg.HKEY_LOCAL_MACHINE, "HKLM"), (winreg.HKEY_CURRENT_USER, "HKCU")):
                try:
                    with winreg.OpenKey(root, r"SYSTEM\CurrentControlSet\Control\Session Manager\Environment") as k:
                        v, _t = winreg.QueryValueEx(k, "TAS_INSTALL_DIR")
                        cands.append((Path(v), f"{label} 注册表 TAS_INSTALL_DIR"))
                except Exception:
                    pass
                try:
                    with winreg.OpenKey(root, r"Environment") as k:
                        v, _t = winreg.QueryValueEx(k, "TAS_INSTALL_DIR")
                        cands.append((Path(v), f"{label} 注册表 TAS_INSTALL_DIR"))
                except Exception:
                    pass
        except Exception:
            pass
        for pf in (os.environ.get("ProgramFiles"), os.environ.get("ProgramFiles(x86)")):
            if pf:
                cands.append((Path(pf) / "DAS64", "Program Files\\DAS64"))
                cands.append((Path(pf) / "Infineon" / "DAS", "Program Files\\Infineon\\DAS"))
                cands.append((Path(pf) / "Infineon" / "DAS64", "Program Files\\Infineon\\DAS64"))
    for d, src in cands:
        try:
            if (d / "bin" / "tas_server.exe").exists():
                return d, src
        except Exception:
            pass
    return None, None


def install_das(target, installer):
    das_dir = target / "DAS"
    if (das_dir / "bin" / "tas_server.exe").exists():
        log(f"  DAS 已安装在 {das_dir}，跳过安装")
        return True
    if installer is None:
        return False
    log(f"  运行安装包: {installer.name} -> {das_dir}")
    log_file = target / "deploy" / "das_install.log"
    try:
        das_dir.mkdir(parents=True, exist_ok=True)
        cmd = [
            str(installer), "/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART",
            f"/DIR={das_dir}", f"/LOG={log_file}",
        ]
        proc = subprocess.Popen(cmd)
        rc = proc.wait(timeout=600)
    except subprocess.TimeoutExpired:
        log("  [警告] DAS 安装超过 600 秒未结束，请检查是否有 UAC 弹窗或安装界面等待确认")
        return (das_dir / "bin" / "tas_server.exe").exists()
    except Exception as e:
        log(f"  [错误] 启动安装包失败: {e}")
        return False
    ok = (das_dir / "bin" / "tas_server.exe").exists()
    if ok:
        log(f"  DAS 安装完成（退出码 {rc}），日志: {log_file}")
    else:
        log(f"  [错误] DAS 安装后未找到 {das_dir / 'bin' / 'tas_server.exe'}（退出码 {rc}）")
        log("  可能原因：未以管理员权限运行、UAC 被取消。请右键以管理员身份打开终端后重试。")
        if log_file.exists():
            try:
                tail = log_file.read_text(encoding="utf-8", errors="ignore").splitlines()[-8:]
                log("  安装日志末尾:\n    " + "\n    ".join(tail))
            except Exception:
                pass
    return ok


def install_toolchain(target):
    tc_dir = target / TOOLCHAIN_DIR
    gcc = tc_dir / "bin" / "tricore-elf-gcc.exe"
    if gcc.exists():
        log(f"  工具链已存在: {tc_dir}")
        return gcc
    zip_path = target / TOOLCHAIN_ZIP_NAME
    if not zip_path.exists():
        for cand in [Path.home() / "Downloads" / TOOLCHAIN_ZIP_NAME, target.parent / TOOLCHAIN_ZIP_NAME]:
            if cand.exists() and cand.stat().st_size == TOOLCHAIN_ZIP_SIZE:
                log(f"  使用已有压缩包: {cand}")
                shutil.copy2(cand, zip_path)
                break
    if not zip_path.exists():
        download_file(TOOLCHAIN_URL, zip_path, TOOLCHAIN_ZIP_SIZE, "TriCore GCC 13.4.1")
    log(f"  解压到 {target} ...")
    try:
        with zipfile.ZipFile(zip_path) as z:
            bad = z.testzip()
            if bad:
                fail(f"压缩包损坏（{bad}）。删除 {zip_path} 后重新运行脚本。")
            z.extractall(target)
    except zipfile.BadZipFile:
        fail(f"压缩包损坏: {zip_path}。删除后重新运行脚本。")
    if not gcc.exists():
        fail(f"解压后未找到 {gcc}")
    log(f"  工具链解压完成: {tc_dir}")
    return gcc


def install_vscode_extension():
    if find_extension_dir():
        log("  VS Code 扩展已安装: " + Path(find_extension_dir()).name)
        return True
    code = find_code_cli()
    if not code:
        log("  [提示] 未找到 VS Code 的 code 命令，请手动在 VS Code 扩展市场安装 AURIX Debugger（fabtrie.aurix-debugger）")
        return False
    log("  正在通过 VS Code 命令行安装扩展 fabtrie.aurix-debugger（需要联网）...")
    try:
        r = subprocess.run([code, "--install-extension", EXT_ID, "--force"], capture_output=True,
                           text=True, encoding="utf-8", errors="ignore", timeout=300)
        out = (r.stdout + "\n" + r.stderr).strip()
        log("  " + out.replace("\n", "\n  ")[:1200])
        ok = find_extension_dir() is not None
        if ok:
            log("  扩展安装完成: " + Path(find_extension_dir()).name)
        else:
            log("  [警告] 扩展安装命令结束但未找到扩展目录；请打开 VS Code 后在扩展市场手动安装 AURIX Debugger")
        return ok
    except Exception as e:
        log(f"  [警告] 安装扩展失败: {e}；请手动在 VS Code 扩展市场安装 AURIX Debugger")
        return False


def build_project(target, gcc, das_dir=None, project_name="MyTc377App"):
    project = target / "projects" / project_name
    script = project / "tools" / "build.py"
    if not script.exists():
        log(f"  [错误] 找不到 {script}")
        return False
    env = os.environ.copy()
    tc_bin = gcc.parent
    das_bin = (Path(das_dir) / "bin") if das_dir else (target / "DAS" / "bin")
    path_parts = [str(tc_bin)]
    if das_bin.exists():
        path_parts.append(str(das_bin))
    env["PATH"] = os.pathsep.join(path_parts + [env.get("PATH", "")])
    if das_dir:
        env["TAS_INSTALL_DIR"] = str(das_dir)
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUTF8"] = "1"
    # Redirect GCC temporary files into the project so an unreadable system
    # TEMP directory cannot break the self-check build.
    tmp_dir = project / "build" / "tmp"
    try:
        tmp_dir.mkdir(parents=True, exist_ok=True)
        for key in ("TMP", "TEMP", "TMPDIR"):
            env[key] = str(tmp_dir)
    except Exception as e:
        log(f"  [警告] 无法创建 {tmp_dir}: {e}，继续使用系统临时目录")
    log(f"  编译自检 [{project_name}]: python {script} clean  (首次约 1-2 分钟)")
    t0 = time.time()
    try:
        r = subprocess.run([sys.executable, str(script), "clean"], cwd=str(project), env=env,
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=600)
    except subprocess.TimeoutExpired:
        log("  [错误] 编译超时（600 秒）")
        return False
    out = (r.stdout + "\n" + r.stderr).strip()
    tail = "\n".join(out.splitlines()[-12:])
    if out:
        log("  " + tail.replace("\n", "\n  "))
    ok = r.returncode == 0 and (project / "build" / "app.elf").exists() and (project / "build" / "app.hex").exists()
    log(f"  编译自检 [{project_name}]: {'成功' if ok else '失败'}，用时 {time.time()-t0:.1f}s")
    return ok


def main():
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description="Infineon AURIX TC3xx VS Code 环境部署脚本")
    ap.add_argument("--target", required=False, help="部署目标文件夹（必须纯英文、无中文，例如 D:\\AURIX_VSCode；省略时默认使用仓库所在目录）")
    ap.add_argument("--das-installer", default=None, help="TAS/DAS 安装包路径（TAS_V8_5_0_SETUP.exe）")
    ap.add_argument("--no-vscode", action="store_true", help="不自动安装 VS Code 扩展")
    ap.add_argument("--skip-build", action="store_true", help="跳过最后的编译自检")
    ap.add_argument("--skip-path", action="store_true", help="不修改当前用户 PATH（高级/测试用）")
    args = ap.parse_args()

    if os.name != "nt":
        fail("本脚本当前只支持 Windows（DAS 与 TriCore GCC Windows 包）。")

    repo_root = Path(__file__).resolve().parent.parent
    if not args.target:
        # 默认部署到仓库所在目录，不要求用户手动输入。
        args.target = str(repo_root)
        log(f"未指定 --target，默认使用仓库所在目录: {args.target}")
    if not check_ascii_path(args.target):
        fail("目标路径包含中文或非 ASCII 字符：\n  " + args.target +
             "\n请换一个纯英文路径（例如 D:\\AURIX_VSCode）后重新运行。\n"
             "原因：TriCore GCC / DAS / 调试脚本对中文路径兼容性差。")
    target = Path(args.target).expanduser().resolve()
    target.mkdir(parents=True, exist_ok=True)
    if " " in str(target):
        log("[警告] 目标路径含空格，可能导致部分工具异常；建议使用无空格纯英文路径。")

    log("=" * 64)
    log("Infineon AURIX TC3xx (VS Code) 部署")
    log("=" * 64)
    log(f"仓库目录: {repo_root}")
    log(f"目标目录: {target}")

    state = {
        "target": str(target),
        "time": time.strftime("%Y-%m-%d %H:%M:%S"),
        "das": False, "toolchain": False, "toolchain_version": None,
        "extension": False, "build": False, "project": str(target / "projects" / "MyTc377App"),
    }

    # 1. 放置工程与 GUI
    log("\n[1/6] 准备工程与图形界面")
    if repo_root != target:
        copy_tree_if_needed(repo_root / "projects", target / "projects")
        copy_tree_if_needed(repo_root / "gui", target / "gui")
        copy_tree_if_needed(repo_root / "deploy", target / "deploy")
        if (repo_root / "docs").is_dir():
            copy_tree_if_needed(repo_root / "docs", target / "docs")
        for docname in ("README.md", "CHANGELOG.md"):
            src_doc = repo_root / docname
            dst_doc = target / docname
            if src_doc.exists() and not dst_doc.exists():
                shutil.copy2(src_doc, dst_doc)
                log(f"  已复制 {docname}")
    else:
        log("  仓库就在目标目录中，跳过复制")
    project = target / "projects" / "MyTc377App"
    if not (project / "tools" / "build.py").exists():
        fail(f"缺少工程文件: {project / 'tools' / 'build.py'}")

    # 2. DAS
    log("\n[2/6] 安装 Infineon TAS/DAS 到 <target>\\DAS")
    existing_das, das_src = find_existing_das(target)
    installer = None
    if existing_das is not None:
        das_ok = True
        das_dir = existing_das
        if existing_das.resolve() != (target / "DAS").resolve():
            log(f"  复用已安装的 DAS/TAS: {existing_das}（来源: {das_src}）")
        else:
            log(f"  DAS 已安装在 {existing_das}，跳过安装")
    else:
        installer = find_das_installer(target, args.das_installer)
        das_ok = install_das(target, installer)
        das_dir = (target / "DAS") if das_ok else None
    state["das"] = das_ok
    state["das_dir"] = str(das_dir) if das_ok else None
    if not das_ok and installer is None and not (target / "DAS" / "bin" / "tas_server.exe").exists():
        log("  未找到 TAS/DAS 安装包（TAS_V8_5_0_SETUP.exe）。")
        log("  请用浏览器打开下面的 Infineon 软件页面，登录/注册免费 myInfineon 账号后下载 Windows 版：")
        log("    " + DAS_INFO_URL)
        log("  下载后把 TAS_V8_5_0_SETUP.exe 放到下面任一位置，再重新运行本脚本：")
        log("    " + str(target / "TAS_V8_5_0_SETUP.exe"))
        log("    " + str(Path.home() / "Downloads" / "TAS_V8_5_0_SETUP.exe"))
        log("  或使用参数: --das-installer <安装包完整路径>")
        log("  说明：TAS/DAS 是 Infineon 的闭源安装包，本仓库不直接分发；工具链和工程会继续装好。")

    # 3. 工具链
    log("\n[3/6] 安装 TriCore GCC 13.4.1")
    gcc = install_toolchain(target)
    ver = get_gcc_version(gcc)
    state["toolchain"] = True
    state["toolchain_version"] = ver
    log("  编译器自检: " + (ver or "无法运行 --version"))

    # 4. PATH
    log("\n[4/6] 配置当前用户 PATH")
    if args.skip_path:
        log("  已跳过（--skip-path）")
    else:
        dirs = [gcc.parent]
        if das_dir and (das_dir / "bin").exists():
            dirs.append(das_dir / "bin")
        elif (target / "DAS" / "bin").exists():
            dirs.append(target / "DAS" / "bin")
        add_to_user_path(dirs)

    # 5. VS Code 扩展
    log("\n[5/6] VS Code 扩展（AURIX Debugger）")
    ext_ok = False if args.no_vscode else install_vscode_extension()
    if find_extension_dir():
        ext_ok = True
    state["extension"] = ext_ok

    # 6. 编译自检
    log("\n[6/6] 示例工程编译自检")
    if args.skip_build:
        log("  已跳过（--skip-build）")
        build_ok = False
        build_tc264_ok = False
    else:
        build_ok = build_project(target, gcc, das_dir if das_ok else None, "MyTc377App")
        build_tc264_ok = False
        if build_ok and (target / "projects" / "MyTc264App" / "tools" / "build.py").exists():
            build_tc264_ok = build_project(target, gcc, das_dir if das_ok else None, "MyTc264App")
    state["build"] = build_ok
    state["build_tc264"] = build_tc264_ok

    state_path = target / "deploy_state.json"
    try:
        state_path.write_text(json.dumps(state, ensure_ascii=False, indent=2), encoding="utf-8")
    except Exception:
        pass

    log("\n" + "=" * 64)
    log("部署结果")
    log("=" * 64)
    def line(ok, name, extra=""):
        log(f"  [{'OK' if ok else '!!'}] {name}" + (f"  {extra}" if extra else ""))
    line(state["das"], "Infineon DAS/TAS", state.get("das_dir") or str(target / "DAS"))
    line(state["toolchain"], "TriCore GCC", ver or "")
    line(ext_ok, "VS Code 扩展 AURIX Debugger")
    line(build_ok, "TC377 示例工程编译 (MyTc377App)", str(project / "build" / "app.hex"))
    if (target / "projects" / "MyTc264App" / "tools" / "build.py").exists():
        line(build_tc264_ok, "TC264 示例工程编译 (MyTc264App，仅编译)",
             str(target / "projects" / "MyTc264App" / "build" / "app.hex"))
    log("")
    log("接下来：")
    log("  1. 重启 VS Code（以及已打开的终端），让新的 PATH 生效。")
    log(f"  2. VS Code 打开工程: {project}")
    log("     按 Ctrl+Shift+B 编译；Run and Debug 选择 AURIX Debug (TC377) 按 F5 烧录/调试。")
    log(f"  3. 图形界面: 双击 {target / 'gui' / 'run_gui.bat'}")
    log(f"     或运行: python {target / 'gui' / 'infineon_gui.py'}")
    log(f"  4. 详细说明见 {target / 'README.md'}（第 3 部分“用户使用手册”）。")
    if not state["das"]:
        log("\n[需要用户操作] 还缺 TAS/DAS 安装包：请按第 2 步提示下载 TAS_V8_5_0_SETUP.exe 后重新运行本脚本。")
        sys.exit(2)
    if not args.skip_build and (not build_ok or not build_tc264_ok):
        log("\n[错误] 编译自检未通过，请查看上面的编译器输出。")
        sys.exit(1)
    log("\n全部完成。")


if __name__ == "__main__":
    main()
