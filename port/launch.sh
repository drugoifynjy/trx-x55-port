#!/bin/sh
DIR=$(cd "$(dirname "$0")" && pwd)

export TRX_DIR="${TRX_DIR:-$DIR}"
export TRX_CONFIG_DIR="${TRX_CONFIG_DIR:-$DIR/cfg}"
export TRX_GAMES_DIR="${TRX_GAMES_DIR:-$DIR/games}"
export TRX_SAVES_DIR="${TRX_SAVES_DIR:-/roms/saves/trx}"
export TRX_SCREENSHOTS_DIR="${TRX_SCREENSHOTS_DIR:-$TRX_SAVES_DIR/screenshots}"
export TRX_CACHE_DIR="${TRX_CACHE_DIR:-$TRX_SAVES_DIR/cache}"

# Build a lib dir like x55-run-port does, but force-override a few libs
# whose system copies are ABI-incompatible with this bundle (OpenSSL w/o ENGINE).
OVR=/tmp/trx-libs
rm -rf "$OVR"
mkdir -p "$OVR"
for f in "$DIR/lib"/*.so.* "$DIR/lib"/*.so; do
    [ -f "$f" ] || continue
    n=$(basename "$f")
    case "$n" in
        libssl.so.3|libcrypto.so.3)
            ln -sf "$f" "$OVR/$n"
            echo "libs: force bundle $n"
            ;;
        *)
            if [ -e "/usr/lib/$n" ] || [ -e "/lib/$n" ]; then
                :
            else
                ln -sf "$f" "$OVR/$n"
            fi
            ;;
    esac
done
export LD_LIBRARY_PATH="$OVR:/usr/lib:/lib"

mkdir -p "$TRX_SAVES_DIR" "$TRX_SCREENSHOTS_DIR" "$TRX_CACHE_DIR" 2>/dev/null

echo "TRX bundle: $DIR"
echo "SDL_VIDEODRIVER=${SDL_VIDEODRIVER:-<default>} DISPLAY=${DISPLAY:-<none>}"
echo "TRX_GL=${TRX_GL:-<auto>}"

# x55-inputd virtual pad (045e:028e, Atari Xbox 360 Game Controller).
# Correct GUID (was wrong before so override was ignored). L2/R2 are physical
# digital buttons (joy b6/b7) on X55; mapped as trigger sources (b6/b7) so SDL
# emits trigger axis events. Bind as trigger axes in TRX.
export SDL_GAMECONTROLLERCONFIG="030003f05e0400008e02000000000000,Xbox 360 Controller,a:b0,b:b1,back:b8,dpdown:h0.4,dpleft:h0.8,dpright:h0.2,dpup:h0.1,leftshoulder:b4,leftstick:b10,lefttrigger:b6,leftx:a0,lefty:a1,rightshoulder:b5,rightstick:b11,righttrigger:b7,rightx:a3,righty:a4,start:b9,x:b2,y:b3,platform:Linux,"

# X55 convention: Start+Select exits the game.
python3 "$DIR/exit_watcher.py" >/tmp/trx-exit-watch.log 2>&1 &

exec "$DIR/TRX" "$@"