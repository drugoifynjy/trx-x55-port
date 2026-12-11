#!/bin/bash
# PORTMASTER: trx.zip, TRX.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
elif [ -d "/storage/.config/PortMaster/" ]; then
  controlfolder="/storage/.config/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls 2>/dev/null || true

GAMEDIR=/$directory/ports/trx

# X55 OS path: environment is already prepared by x55-run-port (X11/Weston,
# SDL, audio). Use the X55-specific launch.sh which also contains the
# controller mapping and Start+Select exit watcher.
if [ -x "/usr/bin/x55-run-port" ] && [ -f "$GAMEDIR/launch.sh" ]; then
  cd "$GAMEDIR" || exit 1
  if [ -n "${TRX_ENGINE:-}" ] && [ "${TRX_ENGINE}" != "1" ]; then
    exec ./launch.sh -e "$TRX_ENGINE" "$@"
  fi
  exec ./launch.sh "$@"
fi

CONFDIR="$GAMEDIR/conf"

mkdir -p "$CONFDIR"
cd "$GAMEDIR" || exit 1

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export XDG_DATA_HOME="$CONFDIR"
export XDG_CONFIG_HOME="$CONFDIR"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

export TRX_DIR="${TRX_DIR:-$GAMEDIR}"
export TRX_CONFIG_DIR="${TRX_CONFIG_DIR:-$GAMEDIR/cfg}"
export TRX_GAMES_DIR="${TRX_GAMES_DIR:-$GAMEDIR/games}"
export TRX_SAVES_DIR="${TRX_SAVES_DIR:-$GAMEDIR/saves}"
export TRX_SCREENSHOTS_DIR="${TRX_SCREENSHOTS_DIR:-$GAMEDIR/screenshots}"
export TRX_CACHE_DIR="${TRX_CACHE_DIR:-$GAMEDIR/cache}"
mkdir -p "$TRX_CONFIG_DIR" "$TRX_SAVES_DIR" "$TRX_SCREENSHOTS_DIR" "$TRX_CACHE_DIR"

DEVICE_ARCH="${DEVICE_ARCH:-aarch64}"
export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$GAMEDIR/libs:$LD_LIBRARY_PATH"

if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
elif [ -f "${controlfolder}/libgl_default.txt" ]; then
  source "${controlfolder}/libgl_default.txt"
fi

# Prefer arch-suffixed binary if present, else plain TRX.
TRX_BIN="$GAMEDIR/TRX.${DEVICE_ARCH}"
if [ ! -f "$TRX_BIN" ] && [ -f "$GAMEDIR/TRX" ]; then
  TRX_BIN="$GAMEDIR/TRX"
fi
if [ ! -f "$TRX_BIN" ]; then
  echo "TRX binary not found. Expected $GAMEDIR/TRX.${DEVICE_ARCH} or $GAMEDIR/TRX"
  pm_finish
  exit 1
fi
chmod +x "$TRX_BIN" 2>/dev/null

# TRX has native SDL gamepad support. gptokeyb can cause double input on some
# devices; enable only if you need a keyboard-mapping fallback.
# $GPTOKEYB "$(basename "$TRX_BIN")" -c "$GAMEDIR/trx.gptk" &

if command -v pm_platform_helper >/dev/null 2>&1; then
  pm_platform_helper "$TRX_BIN"
fi

# Usage: ./TRX.sh      -> TR1
#        ./TRX.sh -e 2 -> TR2
#        ./TRX.sh -e 3 -> TR3
# TRX2.sh / TRX3.sh wrappers set TRX_ENGINE.
TRX_ENGINE="${TRX_ENGINE:-1}"
if [ "$TRX_ENGINE" != "1" ]; then
  "$TRX_BIN" -e "$TRX_ENGINE" "$@"
else
  "$TRX_BIN" "$@"
fi

status=$?
if command -v pm_finish >/dev/null 2>&1; then
  pm_finish
fi
exit $status
