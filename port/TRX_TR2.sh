#!/bin/bash
# TRX Tomb Raider 2 on X55 OS.
GAMEDIR=/roms/ports/trx
cd "$GAMEDIR" || exit 1
exec ./launch.sh -e 2 "$@"