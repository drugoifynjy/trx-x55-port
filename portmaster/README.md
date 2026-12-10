## Notes

Draft PortMaster package template for **TRX (Tomb Raider 1-3)** on aarch64 handheld CFWs.

- Upstream engine: https://github.com/LostArtefacts/TRX (GPL-3.0)
- This template was prepared for Powkiddy X55/X55 OS first; PortMaster packaging is **untested** and may need adjustments.
- No game assets are included.

## Installation

1. Build or provide a compatible `TRX` binary for your target device/CFW (aarch64).
2. Place it as `ports/trx/TRX.aarch64` (or adjust `TRX.sh`).
3. Copy original game data into:
   - `ports/trx/games/tr1/`
   - `ports/trx/games/tr2/` (include `levels/` and `main.sfx`; add `music/` or audio files for music)
   - `ports/trx/games/tr3/` (include `levels/` and `main.sfx`; add `music/` or audio files for music)
4. If needed, copy required runtime libs into `ports/trx/libs.aarch64/`.

## Controls

TRX supports SDL controllers natively. The included `gptk` is only a minimal fallback and may need tuning per device.

## License

TRX is GPL-3.0. Keep license notices and provide source/patches when redistributing binaries.
