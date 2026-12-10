---
name: PortMaster request
about: Request/help track PortMaster packaging for this port
title: "PortMaster: TRX (TR1-TR3) on X55 / aarch64"
labels: ["portmaster", "packaging"]
assignees: []
---

## Summary

Request to package/adapt TRX (Tomb Raider 1-3) X55 port for PortMaster (or provide guidance).

## Device / platform

- Device: Powkiddy X55
- SoC: RK3566 (aarch64)
- GPU/GL: Mali-G52, Panfrost, OpenGL 3.1 / GLES3.1
- OS: X55 OS (Buildroot), Weston/XWayland
- Current launcher: `/roms/ports/*.sh` via `x55-run-port`

## What works

- TR1 runs
- TR2/TR3 run with data installed
- Gamepad input (virtual Xbox 360 pad via `x55-inputd`) with mapping fixes
- Start+Select exit watcher

## Notes

- No game assets can be distributed.
- Users must provide their own TR1/TR2/TR3 data.
- Upstream engine: https://github.com/LostArtefacts/TRX (GPL-3.0)

## Needed for PortMaster

- [ ] PortMaster-compatible folder/layout
- [ ] `port.json` / metadata
- [ ] Install instructions for game data placement
- [ ] Test on PortMaster-supported CFW/device targets
