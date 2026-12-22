#!/usr/bin/env python3
"""Build MyTc264App (Seekfree TC264 / TC26xB Library + iLLD) with TriCore GCC.

Usage (from project root, or any directory):
    python tools/build.py [clean]

Outputs:
    build/app.elf  - ELF with debug info (for vs code symbolFiles)
    build/app.hex  - Intel HEX (for flashFiles)
    build/app.map  - linker map

Temporary files used by GCC are always written to build/tmp inside the
project, never to the system TEMP directory (which may be unreadable).
"""
import glob
import json
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO = os.path.dirname(os.path.dirname(ROOT))
os.chdir(ROOT)

GCC = "tricore-elf-gcc"
OBJCOPY = "tricore-elf-objcopy"
SIZE = "tricore-elf-size"

BUILD = "build"
OBJ = os.path.join(BUILD, "obj")
TMP = os.path.abspath(os.path.join(BUILD, "tmp"))
LDSCRIPT = "TC264_Library.ld"
ELFFILE = os.path.join(BUILD, "app.elf")
HEXFILE = os.path.join(BUILD, "app.hex")
MAPFILE = os.path.join(BUILD, "app.map")

CFLAGS = [
    "-mcpu=tc26xx",
    "-O2",
    "-g",
    "-ffunction-sections",
    "-D__CPU__=tc26xb",
    "-D__HIGHTEC__",
    "-Wno-unknown-pragmas",
    "@tools/include.rsp",
]
LDFLAGS = [
    "-mcpu=tc26xx",
    "-nostartfiles",
    "-Wl,-T," + LDSCRIPT,
    "-Wl,--gc-sections",
    "-Wl,-Map=" + MAPFILE,
    "-o", ELFFILE,
]


def _gcc_exe(bin_dir, name):
    for exe in (name + ".exe", name):
        p = os.path.join(bin_dir, exe)
        if os.path.isfile(p):
            return p
    return None


def find_toolchain_bin():
    """Locate TriCore GCC bin dir without relying on the parent process PATH."""
    cands = []
    env_bin = os.environ.get("TRICORE_GCC_BIN")
    if env_bin:
        cands.append(env_bin)
    # deploy_state.json written by deploy/deploy.py (repo root or its parent)
    for base in (REPO, os.path.dirname(REPO)):
        state = os.path.join(base, "deploy_state.json")
        try:
            with open(state, encoding="utf-8") as f:
                data = json.load(f)
            target = data.get("target") or base
            cands.append(os.path.join(target, "tricore-gcc-13.4.1", "bin"))
            cands.append(os.path.join(target, "bin"))
        except Exception:
            pass
        cands += sorted(glob.glob(os.path.join(base, "tricore-gcc-*", "bin")), reverse=True)
    # Walk up from the project directory (projects/MyTc264App -> repo -> parent)
    cur = ROOT
    for _ in range(4):
        cands.append(os.path.join(cur, "tricore-gcc-13.4.1", "bin"))
        cands += sorted(glob.glob(os.path.join(cur, "tricore-gcc-*", "bin")), reverse=True)
        nxt = os.path.dirname(cur)
        if nxt == cur:
            break
        cur = nxt
    for d in os.environ.get("PATH", "").split(os.pathsep):
        if d:
            cands.append(d)
    seen = set()
    for c in cands:
        try:
            key = os.path.normcase(os.path.abspath(c))
        except Exception:
            continue
        if key in seen:
            continue
        seen.add(key)
        if _gcc_exe(c, GCC):
            return os.path.abspath(c)
    return None


def setup_env():
    # Keep every GCC temporary file inside the project so a locked/denied
    # system TEMP directory can never break the build.
    os.makedirs(TMP, exist_ok=True)
    for k in ("TMP", "TEMP", "TMPDIR"):
        os.environ[k] = TMP
    tc_bin = find_toolchain_bin()
    if tc_bin:
        os.environ["PATH"] = os.pathsep.join([tc_bin, os.environ.get("PATH", "")])
    return tc_bin


def run(cmd, env=None):
    try:
        r = subprocess.run(cmd, env=env)
    except FileNotFoundError:
        print("ERROR: cannot start '%s'. Is the TriCore GCC toolchain installed and on PATH? "
              "(run deploy/deploy.py or set TRICORE_GCC_BIN)" % cmd[0])
        sys.exit(1)
    if r.returncode != 0:
        print("FAILED:", " ".join(cmd))
        sys.exit(r.returncode)


def main():
    tc_bin = setup_env()
    if not tc_bin:
        print("ERROR: TriCore GCC not found (tricore-elf-gcc / tricore-elf-objcopy / tricore-elf-size).\n"
              "请先运行 deploy/deploy.py 安装工具链到 <TARGET>\\tricore-gcc-13.4.1，\n"
              "或把它的 bin 目录加入 PATH，或设置环境变量 TRICORE_GCC_BIN。")
        sys.exit(1)
    for tool in (GCC, OBJCOPY, SIZE):
        if not shutil.which(tool, path=os.environ.get("PATH", "")):
            print("ERROR: required tool not found: %s (searched %s)" % (tool, tc_bin))
            sys.exit(1)
    env = os.environ.copy()
    if "clean" in sys.argv[1:] and os.path.isdir(OBJ):
        shutil.rmtree(OBJ)
    os.makedirs(OBJ, exist_ok=True)
    os.makedirs(TMP, exist_ok=True)

    srcs = []
    for pat in [
        "code/*.c",
        "user/*.c",
        "libraries/zf_common/*.c",
        "libraries/zf_components/*.c",
        "libraries/zf_driver/*.c",
        "libraries/zf_device/*.c",
    ]:
        srcs += sorted(glob.glob(pat))
    with open("tools/illd_sources.txt", encoding="utf-8") as f:
        srcs += [line.strip() for line in f if line.strip()]
    srcs.append("trapvec.S")

    objs = []
    for i, src in enumerate(srcs):
        base = os.path.splitext(os.path.basename(src))[0]
        obj = os.path.join(OBJ, f"{i:03d}_{base}.o")
        objs.append(obj)
        if os.path.exists(obj) and os.path.getmtime(obj) >= os.path.getmtime(src):
            continue
        run([GCC] + CFLAGS + ["-c", src, "-o", obj], env=env)

    with open(os.path.join(OBJ, "objs.rsp"), "w", encoding="utf-8") as f:
        # GCC response files treat backslash as escape; always use forward slashes here
        f.write("\n".join(p.replace("\\", "/") for p in objs))
    run([GCC] + LDFLAGS + ["@" + os.path.join(OBJ, "objs.rsp"), "-lm"], env=env)
    run([OBJCOPY, "-O", "ihex", ELFFILE, HEXFILE], env=env)
    run([SIZE, ELFFILE], env=env)
    print("OK: %s (%d bytes), %s (%d bytes)" % (
        ELFFILE, os.path.getsize(ELFFILE), HEXFILE, os.path.getsize(HEXFILE)))


if __name__ == "__main__":
    main()
