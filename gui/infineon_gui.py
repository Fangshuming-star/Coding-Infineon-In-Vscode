#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Infineon AURIX TC3xx 图形化辅助工具（编译 / 烧录 / 复位 / 会话控制 / 串口监视器）。

依赖：Python 3.8+ 标准库（tkinter）。串口监视器需要可选依赖 pyserial。
烧录/调试通过 VS Code 扩展 AURIX Debugger 自带的调试服务 aurix-hub（REST 127.0.0.1:3001）。

命令行用法（也可给 AI/脚本调用）：
    python infineon_gui.py --check
    python infineon_gui.py --build [--clean]
    python infineon_gui.py --flash [--halt]
    python infineon_gui.py --reset run|halt
    python infineon_gui.py --halt | --resume | --step | --close-session
    python infineon_gui.py --open-vscode
"""
import argparse
import ctypes
import glob
import json
import os
import queue
import shutil
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from pathlib import Path

GUI_DIR = Path(__file__).resolve().parent
ROOT = GUI_DIR.parent
DEFAULT_PROJECT = ROOT / "projects" / "MyTc377App"

HUB_BASE = "http://127.0.0.1:3001"
CLIENT = "py:infineon-gui"
SESSION_NAME = "infineon-gui"
SUPPORTED_DEVICES = [
    "TC33x", "TC33xEXT", "TC35x", "TC36x", "TC37x", "TC37xEXT", "TC38x", "TC39x",
]
CREATE_NO_WINDOW = 0x08000000 if os.name == "nt" else 0


# --------------------------------------------------------------------------- #
# 基础工具
# --------------------------------------------------------------------------- #
def config_path() -> Path:
    base = os.environ.get("APPDATA") or str(Path.home())
    folder = Path(base) / "InfineonForCode"
    folder.mkdir(parents=True, exist_ok=True)
    return folder / "gui_config.json"


def load_config() -> dict:
    try:
        return json.loads(config_path().read_text(encoding="utf-8"))
    except Exception:
        return {}


def save_config(cfg: dict) -> None:
    try:
        config_path().write_text(json.dumps(cfg, ensure_ascii=False, indent=2), encoding="utf-8")
    except Exception:
        pass


def find_toolchain_bin():
    for cand in (ROOT / "tricore-gcc-13.4.1" / "bin", ROOT.parent / "tricore-gcc-13.4.1" / "bin"):
        if (cand / "tricore-elf-gcc.exe").exists():
            return cand
    exe = shutil.which("tricore-elf-gcc")
    if exe:
        return Path(exe).parent
    if (ROOT / "tricore-gcc-13.4.1" / "bin").is_dir():
        return ROOT / "tricore-gcc-13.4.1" / "bin"
    return None


def build_env() -> dict:
    env = os.environ.copy()
    tc = find_toolchain_bin()
    extra = []
    if tc:
        extra.append(str(tc))
    das = find_das_dir()
    if das:
        extra.append(str(das / "bin"))
        env.setdefault("TAS_INSTALL_DIR", str(das))
    if extra:
        env["PATH"] = os.pathsep.join(extra + [env.get("PATH", "")])
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUTF8"] = "1"
    return env


def find_das_dir():
    cands = []
    env_dir = os.environ.get("TAS_INSTALL_DIR")
    if env_dir:
        cands.append(Path(env_dir))
    cands += [ROOT / "DAS", ROOT.parent / "DAS"]
    if os.name == "nt":
        for pf in (os.environ.get("ProgramFiles"), os.environ.get("ProgramFiles(x86)")):
            if pf:
                cands.append(Path(pf) / "DAS64")
    for c in cands:
        try:
            if (c / "bin" / "tas_server.exe").exists():
                return c
        except Exception:
            pass
    return None


def find_hub_exe():
    cands = []
    local = os.environ.get("LOCALAPPDATA")
    if local:
        cands.append(Path(local) / "aurix-dbg" / "current" / "aurix-hub.exe")
        ext_globs = [
            Path(os.environ.get("USERPROFILE", str(Path.home()))) / ".vscode" / "extensions" / "fabtrie.aurix-debugger-*",
            Path(os.environ.get("USERPROFILE", str(Path.home()))) / ".vscode-insiders" / "extensions" / "fabtrie.aurix-debugger-*",
        ]
        for pat in ext_globs:
            for ext in sorted(glob.glob(str(pat)), reverse=True):
                cands.append(Path(ext) / "bin" / "aurix-hub.exe")
    w = shutil.which("aurix-hub")
    if w:
        cands.insert(0, Path(w))
    for c in cands:
        try:
            if c.exists():
                return c
        except Exception:
            pass
    return None


def find_vscode_extension():
    home = Path(os.environ.get("USERPROFILE", str(Path.home())))
    for sub in (".vscode", ".vscode-insiders"):
        found = sorted(glob.glob(str(home / sub / "extensions" / "fabtrie.aurix-debugger-*")), reverse=True)
        if found:
            return found[0]
    return None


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


def detect_probe(timeout=8):
    """检测是否插有 Infineon DAP / miniWiggler / FTDI 调试探头。"""
    if os.name != "nt":
        return []
    cmd = (
        "Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | "
        "Where-Object { $_.FriendlyName -match 'DAS|Infineon|FTDI|miniWiggler|JDS|DAP' "
        "-or $_.InstanceId -match 'VID_058B' } | Select-Object -ExpandProperty FriendlyName"
    )
    try:
        r = subprocess.run(
            ["powershell", "-NoProfile", "-Command", cmd],
            capture_output=True, text=True, encoding="utf-8", errors="ignore",
            timeout=timeout, creationflags=CREATE_NO_WINDOW,
        )
        return [x.strip() for x in r.stdout.splitlines() if x.strip()]
    except Exception:
        return []


def get_gcc_version():
    tc = find_toolchain_bin()
    if not tc:
        return None
    exe = tc / "tricore-elf-gcc.exe"
    if not exe.exists():
        exe = tc / "tricore-elf-gcc"
    try:
        r = subprocess.run([str(exe), "--version"], capture_output=True, text=True,
                           encoding="utf-8", errors="ignore", timeout=15, creationflags=CREATE_NO_WINDOW)
        if r.returncode == 0 and r.stdout.strip():
            return r.stdout.splitlines()[0].strip()
    except Exception:
        pass
    return None


def collect_env_info():
    info = {}
    info["python"] = (True, f"Python {sys.version.split()[0]}  ({sys.executable})")
    gcc_ver = get_gcc_version()
    tc = find_toolchain_bin()
    if gcc_ver and tc:
        info["gcc"] = (True, f"{gcc_ver}  [{tc}]")
    elif tc:
        info["gcc"] = (False, f"找到目录但无法运行 tricore-elf-gcc: {tc}")
    else:
        info["gcc"] = (False, "未找到 tricore-elf-gcc（检查 PATH 或 tricore-gcc-13.4.1 目录）")
    das = find_das_dir()
    if das:
        info["das"] = (True, f"DAS/TAS: {das}")
    else:
        info["das"] = (False, "未找到 DAS（tas_server.exe）；请安装 TAS/DAS 或设置 TAS_INSTALL_DIR")
    hub = find_hub_exe()
    if hub:
        info["hub"] = (True, f"aurix-hub: {hub}")
    else:
        info["hub"] = (False, "未找到 aurix-hub.exe（安装 VS Code 扩展 AURIX Debugger 后生成）")
    ext = find_vscode_extension()
    if ext:
        info["ext"] = (True, f"VS Code 扩展: {Path(ext).name}")
    else:
        info["ext"] = (False, "未安装 VS Code 扩展 fabtrie.aurix-debugger")
    probes = detect_probe()
    if probes:
        info["probe"] = (True, "检测到调试探头/设备: " + "; ".join(probes[:3]))
    else:
        info["probe"] = (False, "未检测到 miniWiggler / DAP 探头（无探头仍可编译，烧录/调试会报 TAS: no device connected）")
    return info


# --------------------------------------------------------------------------- #
# AURIX debugger hub REST 接口
# --------------------------------------------------------------------------- #
def api(method, path, payload=None, timeout=60):
    url = HUB_BASE + path
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-Aurix-Client": CLIENT,
        "User-Agent": "InfineonForCode-GUI",
    })
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
            return json.loads(raw.decode("utf-8")) if raw else {}
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", "ignore")
        msg = body
        try:
            parsed = json.loads(body)
            if isinstance(parsed, dict):
                msg = parsed.get("error") or parsed.get("message") or parsed.get("detail") or body
        except Exception:
            pass
        raise RuntimeError(f"HTTP {e.code}: {str(msg)[:1000]}")
    except Exception as e:
        raise RuntimeError(f"无法访问调试服务 {url}: {e}")


def hub_alive():
    try:
        api("GET", "/api/v1/hub", timeout=1.5)
        return True
    except Exception:
        return False


def ensure_hub(logf=print):
    if hub_alive():
        return
    exe = find_hub_exe()
    if not exe:
        raise RuntimeError(
            "未找到 aurix-hub.exe。请先安装 VS Code 扩展 AURIX Debugger（fabtrie.aurix-debugger），"
            "并在 VS Code 里启用过一次，让扩展安装调试服务器到 %LOCALAPPDATA%\\aurix-dbg。")
    logf(f"调试服务未运行，正在启动: {exe}")
    try:
        subprocess.Popen(
            [str(exe), "serve"], cwd=str(exe.parent),
            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            creationflags=CREATE_NO_WINDOW, close_fds=True,
        )
    except Exception as e:
        raise RuntimeError(f"启动 aurix-hub 失败: {e}")
    for _ in range(40):
        time.sleep(0.25)
        if hub_alive():
            logf("调试服务已就绪 (http://127.0.0.1:3001)")
            return
    raise RuntimeError("aurix-hub 已启动但 10 秒内没有响应；可运行 aurix-hub.exe status 查看日志。")


def list_sessions():
    return api("GET", "/api/v1/sessions", timeout=10).get("sessions", [])


def find_our_session():
    for s in list_sessions():
        if s.get("name") == SESSION_NAME or s.get("session") == SESSION_NAME:
            return s
    return None


def acquire_control():
    try:
        api("POST", f"/api/v1/sessions/{SESSION_NAME}/control", {"ttl_s": 600}, timeout=10)
    except Exception as e:
        raise RuntimeError(f"获取会话控制权失败（可能正被 VS Code 占用控制）: {e}")


def read_launch_config(project):
    p = Path(project) / ".vscode" / "launch.json"
    if not p.exists():
        return {}
    try:
        txt = p.read_text(encoding="utf-8-sig")
        # 兼容 JSONC：去掉整行 // 注释（本项目 launch.json 无注释）
        lines = [ln for ln in txt.splitlines() if not ln.lstrip().startswith("//")]
        data = json.loads("\n".join(lines))
        cfgs = [c for c in data.get("configurations", []) if c.get("type") == "aurixdbg"]
        return cfgs[0] if cfgs else {}
    except Exception:
        return {}


def resolve_in_project(value, project):
    if isinstance(value, dict):
        value = value.get("path", "")
    s = str(value).replace("${workspaceFolder}", str(project))
    p = Path(s)
    if not p.is_absolute():
        p = Path(project) / p
    return str(p.resolve())


def get_flash_and_symbols(project, launch_cfg):
    symbols = [resolve_in_project(x, project) for x in launch_cfg.get("symbolFiles", []) if x]
    flash = [resolve_in_project(x, project) for x in launch_cfg.get("flashFiles", []) if x]
    return symbols, flash


def make_connect(project, device, launch_cfg):
    config_files = [resolve_in_project(x, project) for x in launch_cfg.get("configFiles", []) if x]
    search_dirs = [str((Path(project) / "debug").resolve()), str(Path(project).resolve())]
    for x in launch_cfg.get("searchDirs", []):
        d = resolve_in_project(x, project)
        if d not in search_dirs:
            search_dirs.append(d)
    conn = {
        "device": device,
        "adapter": launch_cfg.get("adapter") or "tas_client",
        "config_files": config_files,
        "search_dirs": search_dirs,
        "commands": list(launch_cfg.get("configCommands", []) or []),
    }
    if launch_cfg.get("ucbWrite"):
        conn["ucb_write"] = True
    return conn


def _friendly_error(msg):
    m = str(msg)
    if "no device connected" in m.lower() or "TAS:" in m:
        return (m + "\n提示：调试服务没有检测到 miniWiggler/DAP 探头或目标板没有供电。"
                    "请检查探头 USB、驱动、DAP 排线和板子供电后再试。")
    if "busy" in m.lower():
        return m + "\n提示：会话正被其他客户端（例如 VS Code 调试）控制；请先在 VS Code 里停止调试，或稍后重试。"
    return m


def do_flash(project, device, halt=False, logf=print, timeout=300):
    logf("检查调试服务 (aurix-hub) ...")
    ensure_hub(logf)
    launch_cfg = read_launch_config(project)
    symbols, flash_files = get_flash_and_symbols(project, launch_cfg)
    if not flash_files:
        raise RuntimeError("launch.json 中没有 flashFiles 配置，无法烧录。")
    for f in flash_files + symbols:
        if not Path(f).exists():
            raise RuntimeError(f"找不到文件: {f}\n请先编译（Ctrl+Shift+B / 点击“编译”）。")
    existing = find_our_session()
    if existing is None:
        logf("打开调试会话并烧录（没有探头时会在这里报 TAS: no device connected）...")
        body = {
            "name": SESSION_NAME,
            "owner_pid": os.getpid(),
            "acquire_control": True,
            "close_on_error": True,
            "wait_s": min(timeout, 120),
            "connect": make_connect(project, device, launch_cfg),
            "launch": {
                "symbols": symbols,
                "flash": {"files": flash_files, "verify": True, "incremental": True},
                "reset": {"halt": bool(halt)},
                "stop_on_entry": bool(halt),
            },
        }
        try:
            res = api("POST", "/api/v1/sessions", body, timeout=timeout)
        except Exception as e:
            raise RuntimeError(_friendly_error(e))
        # open_session 返回 200 也可能 launch 失败（例如没有探头），要检查 launch.phase
        deadline = time.time() + timeout
        while True:
            launch = res.get("launch") or {}
            phase = launch.get("phase")
            if phase == "ready":
                break
            if phase == "failed":
                err = launch.get("error") or "烧录/启动步骤失败"
                raise RuntimeError(_friendly_error(err))
            if phase == "idle":
                raise RuntimeError("调试会话没有执行 launch 步骤（launch.phase=idle）")
            if time.time() > deadline:
                raise RuntimeError("烧录/连接超时；会话仍在启动中，请稍后在界面查看状态或重试。")
            time.sleep(0.5)
            try:
                res = find_our_session() or res
            except Exception:
                pass
        logf(f"烧录完成，会话: {res.get('session', SESSION_NAME)}  状态: {res.get('state', '?')}")
        return res
    logf("复用已打开的会话 infineon-gui，写入 Flash ...")
    acquire_control()
    try:
        res = api("POST", f"/api/v1/sessions/{SESSION_NAME}/flash/write", {
            "files": flash_files, "verify": True, "incremental": True, "erase": False,
        }, timeout=timeout)
        api("POST", f"/api/v1/sessions/{SESSION_NAME}/reset", {"mode": "halt" if halt else "run"}, timeout=30)
    except Exception as e:
        raise RuntimeError(_friendly_error(e))
    logf("烧录完成，已" + ("暂停在复位入口" if halt else "复位并运行"))
    return res


def do_reset(mode, logf=print):
    ensure_hub(logf)
    if not find_our_session():
        raise RuntimeError("当前没有 GUI 打开的调试会话，请先点“烧录并运行”。")
    acquire_control()
    try:
        api("POST", f"/api/v1/sessions/{SESSION_NAME}/reset", {"mode": mode}, timeout=120)
    except Exception as e:
        raise RuntimeError(_friendly_error(e))
    logf(f"已复位: {mode}")


def get_targets():
    return api("GET", f"/api/v1/sessions/{SESSION_NAME}/targets", timeout=10).get("targets", [])


def do_halt(logf=print):
    ensure_hub(logf)
    if not find_our_session():
        raise RuntimeError("当前没有 GUI 打开的调试会话，请先点“烧录并运行”。")
    acquire_control()
    ts = get_targets()
    done = []
    for t in ts:
        if t.get("state") in ("running", "debug_running"):
            api("POST", f"/api/v1/sessions/{SESSION_NAME}/targets/{t['name']}/halt", timeout=30)
            done.append(t["name"])
    logf("已暂停: " + (", ".join(done) if done else "所有内核本来就处于暂停状态"))


def do_resume(logf=print):
    ensure_hub(logf)
    if not find_our_session():
        raise RuntimeError("当前没有 GUI 打开的调试会话，请先点“烧录并运行”。")
    acquire_control()
    ts = get_targets()
    done = []
    for t in ts:
        if t.get("state") in ("halted", "reset"):
            try:
                api("POST", f"/api/v1/sessions/{SESSION_NAME}/targets/{t['name']}/resume", {}, timeout=30)
                done.append(t["name"])
            except Exception as e:
                logf(f"继续 {t['name']} 失败: {e}")
    logf("已继续: " + (", ".join(done) if done else "没有处于暂停状态的内核"))


def do_step(logf=print):
    ensure_hub(logf)
    if not find_our_session():
        raise RuntimeError("当前没有 GUI 打开的调试会话，请先点“烧录并运行”。")
    acquire_control()
    ts = get_targets()
    halted = [t for t in ts if t.get("state") == "halted"]
    if not halted:
        raise RuntimeError("内核没有暂停，无法单步；先点“暂停”。")
    t = halted[0]
    api("POST", f"/api/v1/sessions/{SESSION_NAME}/targets/{t['name']}/step", timeout=30)
    logf(f"单步执行: {t['name']}")


def close_session(logf=print):
    try:
        api("DELETE", f"/api/v1/sessions/{SESSION_NAME}", timeout=30)
        logf("已关闭调试会话 infineon-gui")
    except Exception as e:
        if "404" in str(e) or "not found" in str(e).lower():
            logf("当前没有 GUI 打开的调试会话")
        else:
            raise RuntimeError(_friendly_error(e))


def run_build(project, clean=False, logf=print):
    project = Path(project)
    script = project / "tools" / "build.py"
    if not script.exists():
        raise RuntimeError(
            f"找不到构建脚本: {script}\n"
            "本 GUI 的编译按钮适用于本仓库自带的工程结构（projects/MyTc377App，含 tools/build.py）。")
    cmd = [sys.executable, str(script)] + (["clean"] if clean else [])
    env = build_env()
    logf("$ " + " ".join(cmd))
    p = subprocess.Popen(
        cmd, cwd=str(project), env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        text=True, encoding="utf-8", errors="replace", bufsize=1,
        creationflags=CREATE_NO_WINDOW if os.name == "nt" else 0,
    )
    while True:
        line = p.stdout.readline()
        if not line:
            break
        logf(line.rstrip("\r\n"))
    rc = p.wait()
    if rc != 0:
        raise RuntimeError(f"编译失败，退出码 {rc}")
    logf("编译成功")


# --------------------------------------------------------------------------- #
# GUI
# --------------------------------------------------------------------------- #
def _load_tk():
    import tkinter as tk
    from tkinter import ttk, filedialog, messagebox
    return tk, ttk, filedialog, messagebox


class App:
    def __init__(self, project=None, device=None):
        tk, ttk, filedialog, messagebox = _load_tk()
        self.tk, self.ttk, self.filedialog, self.messagebox = tk, ttk, filedialog, messagebox
        self.cfg = load_config()
        self.project = Path(project or self.cfg.get("project") or DEFAULT_PROJECT)
        self.q = queue.Queue()
        self.busy = False
        self.action_buttons = []

        if os.name == "nt":
            try:
                ctypes.windll.shcore.SetProcessDpiAwareness(1)
            except Exception:
                pass

        self.root = tk.Tk()
        self.root.title("Infineon AURIX TC3xx 工具箱 — 编译 / 烧录 / 调试")
        self.root.geometry("1120x760")
        self.root.minsize(980, 640)
        self._build_style()
        self._build_ui()
        self._load_project_state(initial=True)
        if device:
            self.device_var.set(device)
        self.root.after(100, self._drain_queue)
        self.root.after(300, self.refresh_env_async)
        self.root.after(2000, self._poll_session)

    # ------------------------------------------------------------------ UI --
    def _build_style(self):
        style = self.ttk.Style(self.root)
        try:
            style.theme_use("clam")
        except Exception:
            pass
        style.configure(".", font=("Microsoft YaHei UI", 10))
        style.configure("Title.TLabel", font=("Microsoft YaHei UI", 15, "bold"))
        style.configure("Sub.TLabel", foreground="#555555")
        style.configure("Accent.TButton", font=("Microsoft YaHei UI", 10, "bold"))
        style.configure("Build.TButton", font=("Microsoft YaHei UI", 10, "bold"), foreground="#0b5d1e")
        style.configure("Flash.TButton", font=("Microsoft YaHei UI", 10, "bold"), foreground="#7a2f00")
        style.configure("TLabelframe.Label", font=("Microsoft YaHei UI", 10, "bold"))

    def _build_ui(self):
        tk, ttk = self.tk, self.ttk
        root = self.root
        root.columnconfigure(0, weight=1)
        root.rowconfigure(4, weight=1)

        head = ttk.Frame(root, padding=(12, 10, 12, 2))
        head.grid(row=0, column=0, sticky="ew")
        ttk.Label(head, text="Infineon AURIX TC3xx 工具箱", style="Title.TLabel").pack(side="left")
        ttk.Label(head, text="  编译 / 烧录 / 复位 / 会话控制 / 串口监视器（独立 GUI，可与 VS Code 配合）",
                  style="Sub.TLabel").pack(side="left", padx=(6, 0))

        # 项目
        pf = ttk.LabelFrame(root, text="工程", padding=(10, 6))
        pf.grid(row=1, column=0, sticky="ew", padx=12, pady=(6, 4))
        pf.columnconfigure(1, weight=1)
        ttk.Label(pf, text="工程文件夹:").grid(row=0, column=0, sticky="w")
        self.project_var = tk.StringVar(value=str(self.project))
        ttk.Entry(pf, textvariable=self.project_var).grid(row=0, column=1, sticky="ew", padx=(6, 6))
        ttk.Button(pf, text="浏览...", command=self.browse_project).grid(row=0, column=2, padx=2)
        ttk.Button(pf, text="应用/打开", command=self.apply_project).grid(row=0, column=3, padx=2)
        ttk.Button(pf, text="打开 VS Code", command=self.open_vscode).grid(row=0, column=4, padx=2)
        ttk.Button(pf, text="打开文件夹", command=self.open_folder).grid(row=0, column=5, padx=2)

        # 环境 + 芯片
        ef = ttk.LabelFrame(root, text="环境与目标芯片", padding=(10, 6))
        ef.grid(row=2, column=0, sticky="ew", padx=12, pady=4)
        ef.columnconfigure(1, weight=1)
        top = ttk.Frame(ef)
        top.grid(row=0, column=0, columnspan=2, sticky="ew")
        ttk.Label(top, text="调试芯片 (launch.json 的 device):").pack(side="left")
        self.device_var = tk.StringVar(value="TC37x")
        self.device_cb = ttk.Combobox(top, textvariable=self.device_var, values=SUPPORTED_DEVICES,
                                      width=12, state="readonly")
        self.device_cb.pack(side="left", padx=(6, 6))
        self.device_cb.bind("<<ComboboxSelected>>", self.on_device_change)
        ttk.Label(top, text="示例工程按 TC377(TC37x) 制作；其他型号需匹配的启动文件/链接脚本/库",
                  style="Sub.TLabel").pack(side="left", padx=(4, 8))
        ttk.Button(top, text="刷新环境", command=self.refresh_env_async).pack(side="right")

        self.env_vars = {}
        self.env_labels = {}
        keys = ["gcc", "das", "hub", "ext", "probe", "python"]
        titles = {"gcc": "编译器", "das": "DAS/TAS", "hub": "调试服务", "ext": "VS Code 扩展",
                  "probe": "调试探头", "python": "Python"}
        for i, k in enumerate(keys):
            r, c = 1 + i // 2, (i % 2) * 2
            ttk.Label(ef, text=titles[k] + ":").grid(row=r, column=c, sticky="nw", padx=(0 if c == 0 else 12, 4), pady=1)
            var = tk.StringVar(value="检测中...")
            lbl = tk.Label(ef, textvariable=var, anchor="w", justify="left", fg="#555555",
                           font=("Microsoft YaHei UI", 9))
            lbl.grid(row=r, column=c + 1, sticky="ew", pady=1)
            self.env_vars[k] = var
            self.env_labels[k] = lbl

        # 操作按钮
        bf = ttk.LabelFrame(root, text="操作", padding=(10, 6))
        bf.grid(row=3, column=0, sticky="ew", padx=12, pady=4)
        for c in range(6):
            bf.columnconfigure(c, weight=1)

        def add_btn(row, col, text, cmd, style_name=None, width=None):
            b = ttk.Button(bf, text=text, command=cmd, style=style_name or "TButton")
            b.grid(row=row, column=col, sticky="ew", padx=3, pady=3)
            self.action_buttons.append(b)
            return b

        add_btn(0, 0, "编译 (Ctrl+Shift+B)", lambda: self.start_task("编译", lambda: run_build(self.project, False, self.log)), "Build.TButton")
        add_btn(0, 1, "清理", lambda: self.start_task("清理", lambda: run_build(self.project, True, self.log)))
        add_btn(0, 2, "编译并烧录", self.action_build_flash, "Flash.TButton")
        add_btn(0, 3, "烧录并运行", lambda: self.action_flash(False), "Flash.TButton")
        add_btn(0, 4, "烧录并暂停", lambda: self.action_flash(True), "Flash.TButton")
        add_btn(0, 5, "打开串口监视器", self.open_serial_monitor)

        add_btn(1, 0, "复位并运行", lambda: self.action_session("复位并运行", lambda: do_reset("run", self.log)))
        add_btn(1, 1, "复位并暂停", lambda: self.action_session("复位并暂停", lambda: do_reset("halt", self.log)))
        add_btn(1, 2, "暂停", lambda: self.action_session("暂停", lambda: do_halt(self.log)))
        add_btn(1, 3, "继续运行", lambda: self.action_session("继续运行", lambda: do_resume(self.log)))
        add_btn(1, 4, "单步", lambda: self.action_session("单步", lambda: do_step(self.log)))
        add_btn(1, 5, "关闭调试会话", lambda: self.action_session("关闭调试会话", lambda: close_session(self.log)))

        # 日志
        lf = ttk.LabelFrame(root, text="输出日志", padding=(8, 4))
        lf.grid(row=4, column=0, sticky="nsew", padx=12, pady=4)
        lf.columnconfigure(0, weight=1)
        lf.rowconfigure(0, weight=1)
        self.log_text = tk.Text(lf, wrap="word", height=14, bg="#111418", fg="#d6d6d6",
                                insertbackground="white", font=("Consolas", 9),
                                state="disabled", relief="flat")
        self.log_text.grid(row=0, column=0, sticky="nsew")
        sb = ttk.Scrollbar(lf, orient="vertical", command=self.log_text.yview)
        sb.grid(row=0, column=1, sticky="ns")
        self.log_text.configure(yscrollcommand=sb.set)
        self.log_text.tag_configure("cmd", foreground="#66d9ef")
        self.log_text.tag_configure("ok", foreground="#7ee787")
        self.log_text.tag_configure("err", foreground="#ff7b72")
        self.log_text.tag_configure("warn", foreground="#e3b341")
        self.log_text.tag_configure("info", foreground="#d6d6d6")

        # 状态栏
        sf = ttk.Frame(root, padding=(12, 2, 12, 8))
        sf.grid(row=5, column=0, sticky="ew")
        sf.columnconfigure(1, weight=1)
        self.progress = ttk.Progressbar(sf, mode="indeterminate", length=140)
        self.progress.grid(row=0, column=0, sticky="w", padx=(0, 8))
        self.status_var = tk.StringVar(value="就绪")
        ttk.Label(sf, textvariable=self.status_var).grid(row=0, column=1, sticky="w")
        self.session_var = tk.StringVar(value="调试会话: 未连接")
        ttk.Label(sf, textvariable=self.session_var, foreground="#0b5394").grid(row=0, column=2, sticky="e")

    # ----------------------------------------------------------- 项目/芯片 --
    def _load_project_state(self, initial=False):
        launch = read_launch_config(self.project)
        dev = launch.get("device") or self.cfg.get("device") or "TC37x"
        if dev not in SUPPORTED_DEVICES:
            dev = "TC37x"
        self.device_var.set(dev)
        self.device_cb.configure(values=SUPPORTED_DEVICES)
        if not initial:
            self.log(f"当前工程: {self.project}", "info")
            self.log(f"launch.json device = {dev}", "info")

    def browse_project(self):
        d = self.filedialog.askdirectory(initialdir=str(self.project), title="选择 Infineon 工程文件夹")
        if d:
            self.project_var.set(d)
            self.apply_project()

    def apply_project(self):
        p = Path(self.project_var.get().strip())
        if not p.exists() or not p.is_dir():
            self.messagebox.showerror("路径错误", f"文件夹不存在:\n{p}")
            return
        self.project = p.resolve()
        self.cfg["project"] = str(self.project)
        save_config(self.cfg)
        self._load_project_state()
        self.refresh_env_async()
        self.refresh_session_status_async()

    def on_device_change(self, _event=None):
        dev = self.device_var.get()
        self.cfg["device"] = dev
        save_config(self.cfg)
        lp = Path(self.project) / ".vscode" / "launch.json"
        if not lp.exists():
            self.log(f"未找到 {lp}，仅保存界面选择；请在 launch.json 中设置 device={dev}", "warn")
            return
        try:
            data = json.loads(lp.read_text(encoding="utf-8-sig"))
            changed = False
            for c in data.get("configurations", []):
                if c.get("type") == "aurixdbg":
                    c["device"] = dev
                    changed = True
            if changed:
                lp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
                self.log(f"已把 .vscode/launch.json 的 device 更新为 {dev}", "ok")
                if dev != "TC37x":
                    self.log("注意：当前示例工程的链接脚本/启动代码/逐飞库按 TC377(TC37x) 制作；"
                             "更换芯片型号后还必须使用对应芯片的启动文件、链接脚本和库，否则无法正常启动。", "warn")
            else:
                self.log("launch.json 中没有 type=aurixdbg 的配置", "warn")
        except Exception as e:
            self.log(f"更新 launch.json 失败: {e}", "err")

    def open_vscode(self):
        code = find_code_cli()
        if not code:
            self.messagebox.showwarning("未找到 VS Code", "找不到 code 命令。请手动打开 VS Code 并打开工程文件夹。")
            return
        try:
            subprocess.Popen([code, str(self.project)], creationflags=CREATE_NO_WINDOW)
            self.log(f"已用 VS Code 打开: {self.project}", "ok")
        except Exception as e:
            self.log(f"打开 VS Code 失败: {e}", "err")

    def open_folder(self):
        try:
            if os.name == "nt":
                os.startfile(str(self.project))
            else:
                subprocess.Popen(["xdg-open", str(self.project)])
        except Exception as e:
            self.log(f"打开文件夹失败: {e}", "err")

    # --------------------------------------------------------------- 环境 --
    def refresh_env_async(self):
        def work():
            info = collect_env_info()
            self.q.put(("post", lambda: self._apply_env_info(info)))
        threading.Thread(target=work, daemon=True).start()

    def _apply_env_info(self, info):
        for k, (ok, text) in info.items():
            if k in self.env_vars:
                self.env_vars[k].set(("● " if ok else "○ ") + text)
                self.env_labels[k].configure(fg="#1a7f37" if ok else "#b35c00")

    # --------------------------------------------------------------- 日志 --
    def log(self, text, tag="info"):
        self.q.put(("log", str(text), tag))

    def _append_log(self, text, tag):
        t = self.log_text
        t.configure(state="normal")
        t.insert("end", text + "\n", tag)
        t.see("end")
        t.configure(state="disabled")

    def clear_log(self):
        self.log_text.configure(state="normal")
        self.log_text.delete("1.0", "end")
        self.log_text.configure(state="disabled")

    def copy_log(self):
        try:
            self.root.clipboard_clear()
            self.root.clipboard_append(self.log_text.get("1.0", "end"))
            self.status_var.set("日志已复制到剪贴板")
        except Exception:
            pass

    # ------------------------------------------------------------- 任务执行 --
    def _set_buttons_enabled(self, enabled):
        state = "normal" if enabled else "disabled"
        for b in self.action_buttons:
            try:
                b.configure(state=state)
            except Exception:
                pass

    def start_task(self, label, fn):
        if self.busy:
            self.status_var.set("有任务正在执行，请稍候...")
            return
        self.busy = True
        self._set_buttons_enabled(False)
        self.progress.start(12)
        self.status_var.set(f"正在执行: {label} ...")
        self.log(f"\n>>> {label}  [{time.strftime('%H:%M:%S')}]", "cmd")

        def work():
            ok, res = True, None
            try:
                res = fn()
            except Exception as e:
                ok = False
                self.log(str(e), "err")
            self.q.put(("done", label, ok, res))

        threading.Thread(target=work, daemon=True).start()

    def _on_task_done(self, label, ok):
        self.busy = False
        self._set_buttons_enabled(True)
        self.progress.stop()
        self.status_var.set(("完成: " if ok else "失败: ") + label)
        if ok:
            self.log(f"<<< {label} 完成", "ok")
        else:
            self.log(f"<<< {label} 失败", "err")
        if any(k in label for k in ("烧录", "复位", "暂停", "继续", "单步", "关闭")):
            self.refresh_session_status_async()

    # ------------------------------------------------------------- 按钮动作 --
    def action_build_flash(self):
        def job():
            run_build(self.project, False, self.log)
            return do_flash(self.project, self.device_var.get(), halt=False, logf=self.log)
        self.start_task("编译并烧录", job)

    def action_flash(self, halt):
        label = "烧录并暂停" if halt else "烧录并运行"
        def job():
            return do_flash(self.project, self.device_var.get(), halt=halt, logf=self.log)
        self.start_task(label, job)

    def action_session(self, label, fn):
        self.start_task(label, lambda: fn())

    # ------------------------------------------------------------- 会话状态 --
    def refresh_session_status_async(self):
        def work():
            try:
                sess = find_our_session()
                if not sess:
                    self.q.put(("session", "调试会话: 未连接（点“烧录并运行”开始）"))
                    return
                state = sess.get("state", "?")
                launch = sess.get("launch") or {}
                phase = launch.get("phase", "?")
                parts = [f"会话: {state}", f"launch: {phase}"]
                if launch.get("error"):
                    parts.append("错误: " + str(launch["error"])[:100])
                try:
                    ts = get_targets()
                    for t in ts:
                        st = t.get("state", "?")
                        pc = t.get("pc")
                        s = f"{t.get('name', '?')}={st}"
                        if isinstance(pc, int):
                            s += f" PC=0x{pc:08X}"
                        parts.append(s)
                except Exception:
                    pass
                self.q.put(("session", "调试会话: " + " | ".join(parts)))
            except Exception as e:
                self.q.put(("session", "调试会话: 状态读取失败 " + str(e)[:80]))
        threading.Thread(target=work, daemon=True).start()

    def _poll_session(self):
        self.refresh_session_status_async()
        self.root.after(2500, self._poll_session)

    # --------------------------------------------------------------- 队列 --
    def _drain_queue(self):
        try:
            while True:
                item = self.q.get_nowait()
                kind = item[0]
                if kind == "log":
                    self._append_log(item[1], item[2])
                elif kind == "done":
                    self._on_task_done(item[1], item[2])
                elif kind == "post":
                    try:
                        item[1]()
                    except Exception:
                        pass
                elif kind == "session":
                    self.session_var.set(item[1])
        except queue.Empty:
            pass
        self.root.after(100, self._drain_queue)

    # ------------------------------------------------------------- 帮助 --
    def show_help(self):
        self.messagebox.showinfo(
            "使用帮助",
            "1. 选择工程：默认是仓库自带的 projects/MyTc377App。\n"
            "2. 编译：点“编译”或按 Ctrl+Shift+B（需要 Tools/build.py，首次全量约 75 秒）。\n"
            "3. 烧录：插好 miniWiggler 并给板子上电，点“烧录并运行”。\n"
            "   没有探头会报 TAS: no device connected，这是正常现象。\n"
            "4. 调试：点“烧录并暂停”后可用 暂停/继续/单步/复位；\n"
            "   要打断点、看变量/寄存器，请关闭 GUI 会话后用 VS Code 的 F5 调试。\n"
            "5. 芯片：在“调试芯片”下拉框选择，会写入 .vscode/launch.json 的 device。\n"
            "   示例工程只针对 TC377(TC37x)；其他型号需要匹配的启动文件/链接脚本/库。\n"
            "6. 串口：点“打开串口监视器”，选 COM 口和波特率（逐飞 debug 串口默认 UART0/P14.0/P14.1，115200）。\n"
            "7. GUI 会话与 VS Code 调试会话不能同时占用同一个探头；用 VS Code 调试前先点“关闭调试会话”。"
        )

    # ----------------------------------------------------------- 串口监视器 --
    def open_serial_monitor(self):
        tk, ttk = self.tk, self.ttk
        try:
            import serial
            import serial.tools.list_ports
        except Exception:
            self.messagebox.showinfo(
                "串口监视器需要 pyserial",
                "当前 Python 未安装 pyserial。\n请在终端执行：\n    pip install pyserial\n然后重新打开串口监视器。")
            return
        try:
            ports = [p.device for p in serial.tools.list_ports.comports()]
        except Exception:
            ports = []
        win = tk.Toplevel(self.root)
        win.title("串口监视器")
        win.geometry("760x520")
        win.transient(self.root)
        top = ttk.Frame(win, padding=8)
        top.pack(fill="x")
        ttk.Label(top, text="串口:").pack(side="left")
        port_var = tk.StringVar(value=self.cfg.get("serial_port") or (ports[0] if ports else ""))
        port_cb = ttk.Combobox(top, textvariable=port_var, values=ports, width=14)
        port_cb.pack(side="left", padx=(4, 8))

        def refresh_ports():
            try:
                ps = [p.device for p in serial.tools.list_ports.comports()]
            except Exception:
                ps = []
            port_cb.configure(values=ps)
            if ps and not port_var.get():
                port_var.set(ps[0])
        ttk.Button(top, text="刷新", command=refresh_ports).pack(side="left", padx=2)
        ttk.Label(top, text="波特率:").pack(side="left", padx=(8, 0))
        baud_var = tk.StringVar(value=str(self.cfg.get("serial_baud") or "115200"))
        ttk.Combobox(top, textvariable=baud_var, values=["9600", "57600", "115200", "230400", "460800", "921600"],
                     width=9).pack(side="left", padx=(4, 8))
        open_btn = ttk.Button(top, text="打开串口")
        open_btn.pack(side="left", padx=2)
        ttk.Button(top, text="清空", command=lambda: txt.configure(state="normal") or txt.delete("1.0", "end") or txt.configure(state="disabled")).pack(side="left", padx=2)

        txt = tk.Text(win, wrap="word", bg="#111418", fg="#d6d6d6", font=("Consolas", 10), state="disabled")
        txt.pack(fill="both", expand=True, padx=8, pady=4)
        bottom = ttk.Frame(win, padding=8)
        bottom.pack(fill="x")
        send_var = tk.StringVar()
        ttk.Label(bottom, text="发送:").pack(side="left")
        send_entry = ttk.Entry(bottom, textvariable=send_var)
        send_entry.pack(side="left", fill="x", expand=True, padx=6)
        send_btn = ttk.Button(bottom, text="发送(换行)")
        send_btn.pack(side="left")

        state = {"ser": None, "thread": None, "running": False}

        def append(s):
            txt.configure(state="normal")
            txt.insert("end", s)
            txt.see("end")
            txt.configure(state="disabled")

        def reader():
            ser = state["ser"]
            while state["running"] and ser is not None:
                try:
                    data = ser.readline()
                    if data:
                        append(data.decode("utf-8", errors="replace"))
                except Exception as e:
                    append(f"\n[串口读取错误] {e}\n")
                    state["running"] = False
                    break
            win.after(0, lambda: open_btn.configure(text="打开串口"))

        def toggle():
            if state["running"]:
                state["running"] = False
                try:
                    if state["ser"]:
                        state["ser"].close()
                except Exception:
                    pass
                state["ser"] = None
                open_btn.configure(text="打开串口")
                return
            port = port_var.get().strip()
            if not port:
                self.messagebox.showwarning("串口", "请选择串口（COM 口）。", parent=win)
                return
            try:
                baud = int(baud_var.get())
                state["ser"] = serial.Serial(port, baudrate=baud, timeout=0.3)
            except Exception as e:
                self.messagebox.showerror("串口打开失败", str(e), parent=win)
                return
            self.cfg["serial_port"] = port
            self.cfg["serial_baud"] = baud
            save_config(self.cfg)
            state["running"] = True
            open_btn.configure(text="关闭串口")
            threading.Thread(target=reader, daemon=True).start()
            append(f"[已打开 {port} @ {baud}]\n")

        def send():
            if not state["ser"] or not state["running"]:
                self.messagebox.showinfo("串口", "请先打开串口。", parent=win)
                return
            try:
                state["ser"].write((send_var.get() + "\r\n").encode("utf-8"))
                send_var.set("")
            except Exception as e:
                self.messagebox.showerror("发送失败", str(e), parent=win)

        open_btn.configure(command=toggle)
        send_btn.configure(command=send)
        send_entry.bind("<Return>", lambda e: send())

        def on_close():
            state["running"] = False
            try:
                if state["ser"]:
                    state["ser"].close()
            except Exception:
                pass
            win.destroy()
        win.protocol("WM_DELETE_WINDOW", on_close)

    def run(self):
        self.root.mainloop()


# --------------------------------------------------------------------------- #
# 命令行模式
# --------------------------------------------------------------------------- #
def cli(argv=None):
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    parser = argparse.ArgumentParser(description="Infineon AURIX TC3xx GUI / CLI")
    parser.add_argument("--project", default=None, help="工程文件夹（默认 projects/MyTc377App）")
    parser.add_argument("--device", default=None, help="调试芯片（如 TC37x）")
    parser.add_argument("--check", action="store_true", help="打印环境检查结果")
    parser.add_argument("--build", action="store_true", help="命令行编译")
    parser.add_argument("--clean", action="store_true", help="配合 --build：全量清理后编译")
    parser.add_argument("--flash", action="store_true", help="命令行烧录（需要探头）")
    parser.add_argument("--halt", action="store_true", help="配合 --flash：烧录后暂停在入口")
    parser.add_argument("--reset", choices=["run", "halt"], help="复位")
    parser.add_argument("--resume", action="store_true", help="继续运行")
    parser.add_argument("--step", action="store_true", help="单步")
    parser.add_argument("--close-session", action="store_true", help="关闭 GUI 调试会话")
    parser.add_argument("--open-vscode", action="store_true", help="用 VS Code 打开工程")
    args = parser.parse_args(argv)
    project = Path(args.project).resolve() if args.project else DEFAULT_PROJECT

    if args.check:
        ok = True
        print(f"工程路径: {project}")
        if not (project / "tools" / "build.py").exists():
            print("  [缺少] tools/build.py —— 不是本仓库提供的工程结构")
            ok = False
        info = collect_env_info()
        if not info.get("gcc", (False,))[0]:
            ok = False
        for k, (good, text) in info.items():
            print(("  [OK]   " if good else "  [WARN] ") + text)
        print(f"  build/app.elf: {'存在' if (project/'build'/'app.elf').exists() else '不存在（尚未编译或已清理）'}")
        print(f"  build/app.hex: {'存在' if (project/'build'/'app.hex').exists() else '不存在（尚未编译或已清理）'}")
        return 0 if ok else 1

    if args.build:
        try:
            run_build(project, clean=args.clean, logf=print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.flash:
        cfg = read_launch_config(project)
        dev = args.device or cfg.get("device") or "TC37x"
        try:
            do_flash(project, dev, halt=args.halt, logf=print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.reset:
        try:
            do_reset(args.reset, print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.resume:
        try:
            do_resume(print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.step:
        try:
            do_step(print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.close_session:
        try:
            close_session(print)
            return 0
        except Exception as e:
            print("ERROR:", e, file=sys.stderr)
            return 1

    if args.open_vscode:
        code = find_code_cli()
        if not code:
            print("ERROR: 找不到 code 命令", file=sys.stderr)
            return 1
        subprocess.Popen([code, str(project)], creationflags=CREATE_NO_WINDOW)
        print("已用 VS Code 打开:", project)
        return 0

    app = App(project=project, device=args.device)
    app.run()
    return 0


if __name__ == "__main__":
    sys.exit(cli())
