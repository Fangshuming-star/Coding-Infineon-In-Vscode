#!/usr/bin/env python3
"""Build MyTc377App (Seekfree TC377 Library + iLLD) with TriCore GCC.

Usage (from project root):
    python tools/build.py [clean]

Outputs:
    build/app.elf  - ELF with debug info (for vs code symbolFiles)
    build/app.hex  - Intel HEX (for flashFiles)
    build/app.map  - linker map
"""
import glob
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

GCC = "tricore-elf-gcc"
OBJCOPY = "tricore-elf-objcopy"
SIZE = "tricore-elf-size"

BUILD = "build"
OBJ = os.path.join(BUILD, "obj")
LDSCRIPT = "TC377_Library.ld"
ELFFILE = os.path.join(BUILD, "app.elf")
HEXFILE = os.path.join(BUILD, "app.hex")
MAPFILE = os.path.join(BUILD, "app.map")

CFLAGS = [
    "-mtc162",
    "-O2",
    "-g",
    "-ffunction-sections",
    "-D__CPU__=tc37x",
    "-D__HIGHTEC__",
    "-Wno-unknown-pragmas",
    "@tools/include.rsp",
]
LDFLAGS = [
    "-mtc162",
    "-nostartfiles",
    "-Wl,-T," + LDSCRIPT,
    "-Wl,--gc-sections",
    "-Wl,-Map=" + MAPFILE,
    "-o", ELFFILE,
]


def run(cmd):
    r = subprocess.run(cmd)
    if r.returncode != 0:
        print("FAILED:", " ".join(cmd))
        sys.exit(r.returncode)


def main():
    if "clean" in sys.argv[1:] and os.path.isdir(OBJ):
        shutil.rmtree(OBJ)
    os.makedirs(OBJ, exist_ok=True)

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
        run([GCC] + CFLAGS + ["-c", src, "-o", obj])

    with open(os.path.join(OBJ, "objs.rsp"), "w", encoding="utf-8") as f:
        # GCC response files treat backslash as escape; always use forward slashes here
        f.write("\n".join(p.replace("\\", "/") for p in objs))
    run([GCC] + LDFLAGS + ["@" + os.path.join(OBJ, "objs.rsp"), "-lm"])
    run([OBJCOPY, "-O", "ihex", ELFFILE, HEXFILE])
    run([SIZE, ELFFILE])
    print("OK: %s (%d bytes), %s (%d bytes)" % (
        ELFFILE, os.path.getsize(ELFFILE), HEXFILE, os.path.getsize(HEXFILE)))


if __name__ == "__main__":
    main()
