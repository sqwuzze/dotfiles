# Перевёрнутая демонстрация экрана в Discord/Vesktop (Sway + transform 180)

> Документ составлен с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M).

**Дата:** 2026-12-11
**Статус:** диагностика завершена, фикс НЕ применён (решено обойтись без демки).
Если снова понадобится — весь план ниже готов к исполнению, повторное расследование не нужно.

---

## Проблема

Монитор физически стоит вверх ногами, в sway это компенсируется поворотом (`transform 180`).
В конфиге репозитория привязок к конкретным мониторам нет — поворот задаётся локально:
`~/.config/sway/config.local` (строка `exec_always wlr-randr --output <выход> --transform 180`)
или на живой сессии через `$mod+F2` → «Монитор» (подробнее — README, «Кастомизация»).
Локально всё видно правильно, но при демонстрации экрана в Discord (Vesktop)
** смотрящие видят картинку вверх ногами**.

## Корневая причина (подтверждена по коду и issue)

1. Протокол захвата `wlr-screencopy` на Wayland **не имеет события поворота** —
   композитор отдаёт кадр «как есть в mode-space», т.е. для 180° сразу перевёрнутым.
2. Портал (`xdg-desktop-portal-wlr`) честно передаёт поворот через PipeWire-метаданные
   `SPA_META_VideoTransform`.
3. Но **Discord/Vesktop (Electron/Chromium) эти метаданные вообще не читает** —
   показывает буфер как есть → вверх ногами.

Подтверждено: upstream [issue #83](https://github.com/emersion/xdg-desktop-portal-wlr/issues/83)
(ровно кейс 2-в-1 / tent mode с `transform 180`), закрыт с расчётом «клиенты сами повернут».
Фикс — [PR #420](https://github.com/emersion/xdg-desktop-portal-wlr/pull/420), но он **не смёржен**
и покрывает только 90/270°: функция поворота `xdpw_rotate_buffer` умеет и 180°,
а вот триггер `wlr_prepare_rotation` его отсекает.

## Что НЕ работает (не тратить время)

- **OBS** — оба способа захвата валятся на Wayland (Portal и kmsgrab, которому нужен
  DRM-master, занятый sway).
- **Настройки поворота в Discord/Vesktop** — их не существует (проверен весь `settings.json`).
- **Конфиг portal-wlr** — опции поворота там нет (перечитана man-страница 0.8.1).

---

## Варианты решения

### Вариант 1 (идеальный): физически довернуть монитор

Если кронштейн/стойка позволяет довернуть монитор на 180° — убрать строку
`exec_always wlr-randr ... --transform 180` из `~/.config/sway/config.local`, затем `swaymsg reload`.
Всё станет ровно **бесплатно и навсегда**, систему трогать не нужно.
(Пользователь сказал, что монитор не поворачивается, но стоит перепроверить кронштейн.)

### Вариант 2 (софтовый): собрать portal-wlr из исходников с патчем

Оставить `transform 180` и починить шеринг.

**Шаги:**

1. Один sudo-блок (сборочные зависимости — всё есть в apt, включая заголовки wlroots):
   ```sh
   sudo apt install meson ninja-build scdoc libwayland-dev wayland-protocols \
     libpipewire-0.3-dev libspa-0.2-dev libinih-dev libdrm-dev libgbm-dev \
     libxkbcommon-dev libinput-dev libwlroots-0.19-dev libudev-dev
   ```
   (`git`, `gcc`, `pkg-config` уже есть. `libjsonc-dev` в apt НЕТ — вероятно не нужен,
   проверить при сборке; jsonc используется только draft-chooser'ами, которых в релизе нет.)
   Список зависимостей — apt-эпоха диагностики (Ubuntu); на CachyOS/Arch эквиваленты
   ищите через `pacman -Ss` / `pacman -Fs`.

2. Клонировать `xdg-desktop-portal-wlr`, взять ветку PR #420:
   `louzt/xdg-desktop-portal-wlr` @ `fix/screencast-rotate-transformed-outputs`.

3. Доработать патч под 180° (4 точки — см. ниже).

4. Собрать **без sudo** в домашний префикс:
   ```sh
   meson setup build --prefix=$HOME/.local
   ninja -C build
   ninja -C build install   # уйдёт в ~/.local/libexec/xdg-desktop-portal-wlr, НЕ в bin!
   ```

5. systemd user override — `~/.config/systemd/user/xdg-desktop-portal-wlr.service.d/override.conf`:
   ```ini
   [Service]
   ExecStart=
   ExecStart=%h/.local/libexec/xdg-desktop-portal-wlr
   ```

6. `systemctl --user daemon-reload`. Убить **только** пакетный
   `/usr/libexec/xdg-desktop-portal-wlr` (иначе конфликт D-Bus имени), затем рестарт портала.

7. Тест: включить шеринг в Vesktop, проверить ориентацию у смотрящего.

**Плюс:** в рантайме ноль лишней памяти — подменяется уже работающий демон портала,
ничего не добавляется к RSS. Это в приоритете «каждый мегабайт на счету».
**Минус:** хрупко — после каждого обновления пакета `xdg-desktop-portal-wlr`
юнит будет смотреть на сборку в `~/.local`, и при мажорных изменениях её придётся пересобирать.

---

## Доработка патча под 180° (4 точки)

Функция поворота `xdpw_rotate_buffer` (`src/screencast/screencast_common.c`) уже умеет 180°
(есть `case 180:` и в проверке размеров, и в пиксельном цикле: `sx = sw-1-dx; sy = sh-1-dy`).
Не хватает только того, чтобы её вызвали для 180°:

1. **Триггер** `wlr_prepare_rotation` (`src/screencast/wlr_screencopy.c`):
   сейчас `if (transform != WL_OUTPUT_TRANSFORM_90 && transform != WL_OUTPUT_TRANSFORM_270) return;`
   → добавить `WL_OUTPUT_TRANSFORM_180` в условие.

2. **Проверка размера:** для 90/270 захват — транспонированная логическая
   (`width==height && height==width`); для 180° захват w/h == логическим w/h —
   нужна отдельная ветка проверки.

3. **Маппинг `rotation_degrees`:** сейчас `(transform == 90) ? 270 : 90`
   → для 180° должно давать 180.

4. **Damage** `wlr_rotate_damage`: сейчас только `if (rotation_degrees == 90) {...} else {...270...}`
   → добавить ветку 180°: `dmg->x = capture_width-(x+w); dmg->y = capture_height-(y+h);`
   (w/h без изменений).

---

## Три ловушки systemd-override (из гиста louzt)

1. Проект ставит бинарь в `<prefix>/libexec`, **не** `bin` → ошибка `status=203/EXEC`,
   если прописать путь в `bin`.
2. Старый пакетный бэкенд держит D-Bus имя `org.freedesktop.portal.wlr` → новый падает
   с «failed to acquire service name: File exists». Убивать **только**
   `/usr/libexec/xdg-desktop-portal-wlr` перед рестартом.
3. `pgrep -x` не находит процесс (имя `comm` обрезается до 15 символов → `xdg-desktop-por`)
   → использовать `pgrep -f` + проверку `/proc/<pid>/exe`.

---

## Источники

- Issue #83 (тот же кейс): https://github.com/emersion/xdg-desktop-portal-wlr/issues/83
- PR #420 (фикс поворота, не смёржен): https://github.com/emersion/xdg-desktop-portal-wlr/pull/420
- Гист louzt (оба бага портала + воркэраунды + ловушки override):
  копия рядом — `~/screenshare-flip-fix-louzt-gist.md` (оригинал в /tmp стирается при перезагрузке).

## Текущее состояние системы (на 2026-12-11)

- Выход: DP-порт, active: True, `transform: 180`. Точные имя/модель/режим —
  через `wlr-randr`; для фикса важен сам факт `transform 180`, а не модель монитора.
- `xdg-desktop-portal-wlr` **0.8.1-1**, бинарь `/usr/libexec/xdg-desktop-portal-wlr`
  (не в PATH, флаг `--version` не поддерживается).
- Сессия: Sway 1.11 (sway-nvidia), Ubuntu 26.04 «resolute».
- Vesktop: ручная установка `/opt/Vesktop/vesktop`, в `settings.json` опций поворота нет.