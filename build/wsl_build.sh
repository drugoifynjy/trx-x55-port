#!/bin/bash
# Cross-build TRX for aarch64 (Debian bookworm sysroot).
set -u
SRC=/root/trx-src
BUILD=$SRC/build-arm

cat > /usr/local/bin/arm64-pkg-config <<'EOF'
#!/bin/sh
export PKG_CONFIG_SYSROOT_DIR=/opt/sysroot-arm64
export PKG_CONFIG_LIBDIR=/opt/sysroot-arm64/usr/lib/aarch64-linux-gnu/pkgconfig:/opt/sysroot-arm64/usr/share/pkgconfig
exec /usr/bin/pkg-config "$@"
EOF
chmod +x /usr/local/bin/arm64-pkg-config

rm -rf "$BUILD"
cd "$SRC"
echo "---MESON---"
meson setup build-arm src \
    --cross-file /mnt/d/Projects/trx-arm64/arm64.cross.ini \
    -Dbuildtype=release -Dstaticdeps=false -Dlua_dep=lua5.4 \
    >/tmp/meson_setup.log 2>&1
echo "SETUP=$?"
tail -8 /tmp/meson_setup.log

if [ -f "$BUILD/build.ninja" ]; then
    echo "---NINJA---"
    ninja -C "$BUILD" >/tmp/ninja_build.log 2>&1
    echo "BUILD=$?"
    tail -15 /tmp/ninja_build.log
fi

echo "---RESULT---"
ls -la "$BUILD/TRX" 2>&1
file "$BUILD/TRX" 2>&1
