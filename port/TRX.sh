#!/bin/bash
# PORTMASTER: trx.zip, TRX.sh
#
# TRX (Tomb Raider 1-3 engine) on X55 OS.
# x55-run-port provides XDG_RUNTIME_DIR/HOME/PATH, SDL_VIDEODRIVER=x11 +
# DISPLAY=:0 through Weston's XWayland and SDL_AUDIODRIVER=alsa.
GAMEDIR=/roms/ports/trx
cd "$GAMEDIR" || exit 1
exec ./launch.sh "$@"
