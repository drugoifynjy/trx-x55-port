#!/usr/bin/env python3
"""Assemble a self-contained aarch64 TRX bundle from the cross build."""
import os
import shutil
import subprocess
import sys

SRC = "/root/trx-src"
BUILD = os.path.join(SRC, "build-arm")
SYS = "/opt/sysroot-arm64"
OUT = "/root/trx-arm-bundle"
LEVELS = "/root/tr1levels"
LAUNCH = "/mnt/d/Projects/trx-arm64/launch.sh"
LIBDIRS = [
    os.path.join(SYS, "usr/lib/aarch64-linux-gnu"),
    os.path.join(SYS, "usr/lib/aarch64-linux-gnu/pulseaudio"),
    os.path.join(SYS, "lib/aarch64-linux-gnu"),
    os.path.join(SYS, "usr/lib"),
    os.path.join(SYS, "lib"),
]
EXCLUDE_PREFIXES = (
    "ld-linux-aarch64",
    "libc.so", "libc-",
    "libm.so", "libm-",
    "libmvec",
    "libdl.so",
    "libpthread.so",
    "librt.so",
    "libresolv.so",
    "libutil.so",
    "libnsl.so",
    "libanl.so",
    "libBrokenLocale",
    "libthread_db",
    # GL stack, SDL and the windowing system come from the device.
    "libGL.so", "libGLX", "libGLdispatch", "libGLESv", "libEGL",
    "libOpenGL.so", "libgbm", "libdrm.so",
    "libSDL2-2.0.so.0", "libSDL2.so",
    # These pull a cairo/font stack that conflicts with the X55 firmware.
    # TRX does not use SVG rendering; a stub librsvg is installed below.
    "librsvg-2.so.2",
    "libgdk_pixbuf-2.0.so.0",
    "libpangocairo-1.0.so.0",
    "libpangoft2-1.0.so.0",
    "libpango-1.0.so.0",
)

DEVICE_LIST = "/mnt/d/Projects/trx-arm64/device-libs.txt"
# These are not shipped by the X55 OS, so always bundle our copies even if
# a future firmware happens to gain them.
FORCE_BUNDLE = {
    "libavutil.so.57",
    "libavcodec.so.59",
    "libavformat.so.59",
    "libavfilter.so.8",
    "libswscale.so.6",
    "libswresample.so.4",
    "liblua5.4.so.0",
    "libGLEW.so.2.2",
    # The firmware's OpenSSL is built without the ENGINE API, but
    # librabbitmq (pulled in by FFmpeg) needs it.
    "libssl.so.3",
    "libcrypto.so.3",
}

def load_device_libs():
    try:
        with open(DEVICE_LIST, encoding="utf-8") as f:
            return {line.strip() for line in f if line.strip()}
    except FileNotFoundError:
        return set()

DEVICE_LIBS = load_device_libs()

def is_excluded(name):
    base = os.path.basename(name)
    if any(base.startswith(p) for p in EXCLUDE_PREFIXES):
        return True
    # Prefer the console's own (newer) copies of system libraries.
    return base in DEVICE_LIBS and base not in FORCE_BUNDLE

def needed(path):
    out = subprocess.run(
        ["aarch64-linux-gnu-readelf", "-d", path],
        capture_output=True, text=True, check=True).stdout
    return [l.split("[", 1)[1].split("]", 1)[0]
            for l in out.splitlines() if "(NEEDED)" in l and "[" in l]

def resolve(name):
    """Resolve a soname inside the sysroot, following absolute symlinks
    as if chrooted into the sysroot."""
    for d in LIBDIRS:
        p = os.path.join(d, name)
        if not os.path.lexists(p):
            continue
        for _ in range(8):
            if not os.path.islink(p):
                return p
            t = os.readlink(p)
            if t.startswith("/"):
                p = os.path.join(SYS, t.lstrip("/"))
            else:
                p = os.path.join(os.path.dirname(p), t)
        return p
    return None

STUB_RSVG_C = r'''
#include <stddef.h>
typedef void RsvgHandle;
typedef struct { int width; int height; double em; double ex; } RsvgDimensionData;
void rsvg_handle_get_dimensions(RsvgHandle *h, RsvgDimensionData *dim) {
    if (dim) { dim->width = 0; dim->height = 0; dim->em = 0; dim->ex = 0; }
}
RsvgHandle *rsvg_handle_new_from_data(const unsigned char *data, size_t len, void **err) {
    if (err) *err = (void*)1;
    return (void*)0;
}
int rsvg_handle_render_cairo(RsvgHandle *h, void *cr) { return 0; }
'''

def ensure_rsvg_stub(libdir):
    dst = os.path.join(libdir, "librsvg-2.so.2")
    if os.path.exists(dst):
        return
    src = "/tmp/rsvg_stub.c"
    with open(src, "w") as f:
        f.write(STUB_RSVG_C)
    cc = "/usr/local/bin/arm64-gcc"
    if not os.path.exists(cc):
        cc = "aarch64-linux-gnu-gcc"
    r = subprocess.run([cc, "-shared", "-fPIC", "-Wl,-soname,librsvg-2.so.2",
                        "-o", dst, src], capture_output=True, text=True)
    if r.returncode != 0:
        print("WARNING: failed to build librsvg stub:", r.stderr.strip())


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(os.path.join(OUT, "lib"), exist_ok=True)
    shutil.copy2(os.path.join(BUILD, "TRX"), os.path.join(OUT, "TRX"))
    for sub in ("cfg", "scripts", "modules", "games"):
        src = os.path.join(SRC, "data/trx/ship", sub)
        if os.path.isdir(src):
            shutil.copytree(src, os.path.join(OUT, sub), symlinks=False,
                            ignore=shutil.ignore_patterns("*.phd"))
    if os.path.isdir(LEVELS):
        dst = os.path.join(OUT, "games/tr1/levels")
        os.makedirs(dst, exist_ok=True)
        for fn in os.listdir(LEVELS):
            shutil.copy2(os.path.join(LEVELS, fn), os.path.join(dst, fn))
    if os.path.exists(LAUNCH):
        shutil.copy2(LAUNCH, os.path.join(OUT, "launch.sh"))
        os.chmod(os.path.join(OUT, "launch.sh"), 0o755)

    todo = [os.path.join(OUT, "TRX")]
    seen, copied, missing = set(), [], []
    while todo:
        cur = todo.pop()
        try:
            deps = needed(cur)
        except subprocess.CalledProcessError:
            continue
        for lib in deps:
            if lib in seen:
                continue
            seen.add(lib)
            if is_excluded(lib):
                continue
            real = resolve(lib)
            if real is None:
                missing.append(lib)
                continue
            dst = os.path.join(OUT, "lib", lib)
            if not os.path.exists(dst):
                shutil.copy2(real, dst)
                subprocess.run(["aarch64-linux-gnu-strip", "--strip-unneeded", dst],
                               check=False)
                copied.append(lib)
            todo.append(dst)

    ensure_rsvg_stub(os.path.join(OUT, "lib"))
    subprocess.run(["aarch64-linux-gnu-strip", "--strip-unneeded",
                    os.path.join(OUT, "TRX")], check=False)
    print("COPIED_LIBS:", len(copied))
    for lib in sorted(copied):
        print("  ", lib)
    if missing:
        print("MISSING:", ", ".join(sorted(set(missing))))
    with open(os.path.join(OUT, "LIBS.txt"), "w") as f:
        f.write("\n".join(sorted(copied)) + "\n")
    total = sum(os.path.getsize(os.path.join(dp, fn))
                for dp, _, fns in os.walk(OUT) for fn in fns)
    print("BUNDLE_SIZE_MB:", round(total / 1e6, 1))

if __name__ == "__main__":
    sys.exit(main())
