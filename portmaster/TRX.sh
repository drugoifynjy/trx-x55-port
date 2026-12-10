#!/bin/bash
# PORTMASTER: trx.zip, TRX.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/trx
CONFDIR="$GAMEDIR/conf/"
mkdir -p "$GAMEDIR/conf"
cd "$GAMEDIR"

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

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"

# Use PortMaster-provided libgl if available (GLES/GL compatibility layer).
if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
else
  if [ -f "${controlfolder}/libgl_default.txt" ]; then
    source "${controlfolder}/libgl_default.txt"
  fi
fi

$GPTOKEYB "TRX.${DEVICE_ARCH}" -c "$GAMEDIR/trx.gptk" &
pm_platform_helper "$GAMEDIR/TRX.${DEVICE_ARCH}"

# Default: TR1. Pass -e 2 / -e 3 via custom launch scripts if needed.
./TRX.${DEVICE_ARCH} "$@"

pm_finish
