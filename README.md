# TRX на Powkiddy X55 (RK3566)

Порт/упаковка [TRX](https://github.com/LostArtefacts/TRX) (Tomb Raider 1-3) для **Powkiddy X55** (RK3566, Mali-G52, Panfrost, Buildroot, Weston/XWayland).

**EN:** Port/package scripts for running [TRX](https://github.com/LostArtefacts/TRX) (Tomb Raider 1-3) on Powkiddy X55 (RK3566, aarch64, Panfrost). No game assets included.

- Releases: https://github.com/drugoifynjy/trx-x55-port/releases
- Upstream engine: https://github.com/LostArtefacts/TRX

> В репозитории **нет** игровых данных (уровни/текстуры/аудио из оригинальных игр). Нужны легальные файлы TR1/TR2/TR3.

## Статус

Проверено на устройстве:
- TR1: запускается и играется.
- TR2/TR3: запуск и базовая проверка (данные/звук/управление) после настройки; производительность зависит от сцены.
- FPS cap 30 + FPS counter.
- Управление с геймпада (виртуальный Xbox 360 от `x55-inputd`).
- Выход из игры: **Start + Select** (удержание ~0.5 сек, хук в `launch.sh`).

## Что внутри

- `port/launch.sh` — запуск TRX на X55 (LD_LIBRARY_PATH, env, SDL mapping, exit watcher).
- `port/exit_watcher.py` — выход по Start+Select.
- `port/TRX.sh`, `port/TRX_TR2.sh`, `port/TRX_TR3.sh` — лаунчеры.
- `build/` — скрипты/конфиг для кросс-сборки aarch64 (WSL + Debian bookworm sysroot).
- `docs/controller-menu-back.patch` — небольшой патч TRX: биндим `menu_back` на Select/Back по умолчанию (удобно для геймпада).

## Установка на устройство (вручную)

1. Скопировать папку порта в `/roms/ports/trx` (или аналогичный путь под вашу прошивку).
2. Положить бинарник `TRX` (aarch64) в `/roms/ports/trx/TRX`.
3. Положить нужные runtime-библиотеки в `/roms/ports/trx/lib/` (bundle) или использовать системные.
4. Скопировать лаунчеры `TRX.sh` / `TRX_TR2.sh` / `TRX_TR3.sh` в `/roms/ports/`.
5. Положить игровые данные:
   - TR1: `/roms/ports/trx/games/tr1/` (данные уровня/pc/и т.д. как ожидает TRX)
   - TR2: `/roms/ports/trx/games/tr2/` + `main.sfx` (или symlink на `levels/main.sfx`)
   - TR3: `/roms/ports/trx/games/tr3/` + `main.sfx` (или symlink на `levels/main.sfx`)
6. Запускать через системный запуск портов (X55 OS / `x55-run-port`).

## Управление / нюансы X55

- `x55-inputd` создаёт виртуальный геймпад Xbox 360 (`045e:028e`).
- В `launch.sh` задаётся `SDL_GAMECONTROLLERCONFIG` с корректным GUID и маппингом под этот виртуальный пад:
  - `Start/Select` исправлены (правильные индексы кнопок)
  - `L2/R2` на X55 физически цифровые, но в виртуальном паде приходят как `ABS_Z/ABS_RZ` (оси триггеров) — поэтому в SDL маппятся как `lefttrigger:a2,righttrigger:a5`
  - стики/L3/R3 проброшены
- Для TR2/TR3 в конфиге (`cfg/TR2X.json5`, `cfg/TR3X.json5`) заданы бинды:
  - TR2: `L2=step_left`, `R2=step_right`
  - TR3: `L2=crouch`, `R2=sprint`

## Сборка (кратко)

Сборка делалась в WSL (Ubuntu) с Debian bookworm arm64 sysroot (`/opt/sysroot-arm64`, glibc 2.36-совместимый таргет).

См.:
- `build/arm64.cross.ini`
- `build/wsl_build.sh`
- `build/bundle.py`

Нужны исходники TRX (`src/` layout из репозитория TRX) в `/root/trx-src/src`.

## Важно

- Не публикуйте игровые ассеты/данные TR1-TR3.
- Порт заточен под X55 OS (Weston/XWayland, `x55-run-port`, путь `/roms/ports/...`).
- Для PortMaster может понадобиться адаптация структуры (`port.json`, расположение gamedata, скрипты). Этот репозиторий — база именно под X55.

## Лицензия и атрибуция

- **TRX** — проект [LostArtefacts/TRX](https://github.com/LostArtefacts/TRX), лицензия GPL-3.0 (см. upstream).
- Этот репозиторий содержит только скрипты запуска/сборки и небольшой патч для X55. Код/патч публикуется на условиях **GPL-3.0** (см. `LICENSE`), совместимо с TRX.
- Оригинальная игра Tomb Raider принадлежит её правообладателям. Игровые данные не распространяются.
- Никакие ассеты TR1/TR2/TR3, проприетарные данные или ключи в репозиторий не включены.

Если публикуете форк/бинарник TRX, сохраняйте лицензию GPL-3.0, уведомления об авторских правах и ссылку на исходники.

## Примечание о разработке

При подготовке порта/скриптов использовались LLM-инструменты (в т.ч. для отладки, автоматизации и оформления документации). Финальные изменения проверялись на устройстве.
