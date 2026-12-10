## Notes

Draft PortMaster package template for **TRX (Tomb Raider 1-3)** on aarch64.

- Upstream engine: https://github.com/LostArtefacts/TRX (GPL-3.0)
- Target/test context: Powkiddy X55 running X55 OS (PortMaster installed). **Not yet fully tested as a PortMaster package.**
- No game assets are included.

## Files

- `TRX.sh` / `TRX2.sh` / `TRX3.sh` - launchers (TR1/TR2/TR3)
- `trx/` - port files (binary, libs, gptk, data dirs)
- `port.json`, `gameinfo.xml`, `README.md` - PortMaster metadata

## Installation (manual / draft)

1. Build or provide a compatible `TRX` binary for your target device/CFW (aarch64).
2. Place it as `ports/trx/TRX` (or `ports/trx/TRX.aarch64`).
3. Copy original game data into:
   - `ports/trx/games/tr1/`
   - `ports/trx/games/tr2/` (`data/` or levels as TRX expects, plus `main.sfx`; add music/cdaudio files for music)
   - `ports/trx/games/tr3/` (same + music/cdaudio files)
4. If needed, copy required runtime libs into `ports/trx/libs.aarch64/`.
5. Copy configs to `ports/trx/cfg/` (TR1X.json5 / TR2X.json5 / TR3X.json5) as needed.

## Controls

TRX supports SDL controllers natively. The included `gptk` is a minimal fallback; native SDL input is preferred.

## Known TODO before PortMaster submission

- [ ] Real `screenshot.png` (640x480) and optional `cover.png`
- [ ] Test on PortMaster CFW targets (including X55 OS + PortMaster)
- [ ] Verify libs/runtime dependencies (`libs.aarch64` / glibc compatibility)
- [ ] Confirm final folder/zip layout matches PortMaster rules
- [ ] Include license files in `trx/licenses/`

## License

TRX is GPL-3.0. Keep license notices and provide source/patches when redistributing binaries.
