# dotfiles

![CI](https://github.com/sqwuzze/dotfiles/actions/workflows/ci.yml/badge.svg)

Рабочий стол на **sway** (Wayland): конфиги sway, waybar, fish, mako, wofi,
fuzzel, шрифты, скрипты и установщик.

---

## ⚠️ Прочитай перед установкой

**Это вайбкод.** Все конфиги в этом репозитории собраны и отредактированы
с помощью Claude Code и локальной модели unsloth/Qwen4-35B-A3B-GGUF (UD-Q4_K_M),
а не написаны вручную по строке. Поэтому где-то могут быть решения, которые
автор в момент коммита до конца не понимал.

**Тестировалось только на двух дистрибутивах: Ubuntu и CachyOS.**
На другом железе и в других дистрибутивах — как повезёт: никаких гарантий,
что что-то из этого заведётся.

**Автор ни за что не ручается.** Запуск `install.sh` или копирование конфигов
вручную — **на свой страх и риск**:

- установщик перезаписывает существующие конфиги в `~/.config` (старые
  версии сохраняются в `*.bak-дата`, но рассчитывай только на них);
- автор не отвечает за сломанные сессии, потерянные данные, «у меня работало
  иначе» и вообще за любые последствия установки;
- прочитай конфиги до установки — и сделай свою резервную копию;
- никаких гарантий, явных или подразумеваемых, нет. Используешь — сам решаешь.

### Об авторстве (AI-разметка)

Там, где текст писал ИИ, в файле стоит пометка вида:
`Написано с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)`.
Метки сейчас в: `.config/fish/*` (промпт, палитра, fastfetch, unimatrix),
`README.md`, `docs/screenshare-flip-fix.md`, `install.sh` (доработки),
`scripts/fix-sway-nvidia.sh`, `scripts/make-release.sh`,
`.config/sway/config` (блок «Мониторы — автоматически» + `include config.local`),
`bin/settings-menu` (поворот монитора).
Остальные файлы — конфиги, которые автор собирал сам, тоже с помощью ИИ;
на все они распространяется дисклеймер выше.

---

## Что внутри

| Путь | Что это |
|---|---|
| `.config/sway/config` | конфиг sway: хоткеи (`$mod+Return` — терминал, `$mod+d` — лаунчер, `$mod+F2` — центр настроек, `$mod+Shift+v` — история буфера, `Print` — скриншот), воркспейсы 1–10, отступы/рамки, автозапуск (waybar, mako, nm-applet, история буфера); привязок к конкретным мониторам нет — режимы/поворот задаются на живой сессии (`$mod+F2`) или в локальном `config.local` (см. «Кастомизация») |
| `.config/sway/screenshot.sh`, `clipboard.sh` | скриншот всего экрана в буфер обмена (grim + wl-copy) и история буфера (wofi-dmenu + cliphist) |
| `.config/sway/wallpaper.png` | обои (ставятся через `output * bg`) |
| `.config/waybar/config`, `style.css` | две панели: верхняя (часы, раскладка, воркспейсы, медиа, громкость, кнопка питания в drawer) и нижняя (тасклист, RAM/VRAM, трей в drawer) |
| `.config/waybar/media.sh` | индикатор медиа через MPRIS (D-Bus, python Gio) — playerctl не нужен |
| `.config/waybar/ram.sh`, `vram.sh`, `spinner.sh` | модули RAM, VRAM (через `nvidia-smi`) и спиннер нижней панели |
| `.config/fish/` | конфиг fish: зелёный powerline-промпт CachyOS + fastfetch при старте |
| `.config/fish/colors.fish` | палитра промпта — четыре цвета из логотипа CachyOS |
| `.config/fish/functions/fish_prompt.fish` | сам промпт: две строки, powerline-сегменты, значок CachyOS |
| `.config/fish/functions/unimatrix.fish` | пасхалка: «матричный дождь» (команда `unimatrix` ставится отдельно, например `paru -S unimatrix-git`) |
| `.config/fish/fish_plugins` | плагины через fisher (`nvm.fish`, `fisher`) |
| `.config/mako/config` | уведомления |
| `.config/wofi/`, `.config/fuzzel/` | лаунчеры |
| `.config/fontconfig/conf.d/60-voidstrap-segoe.conf` | подмена системного шрифта на шрифты из `fonts/` |
| `fonts/voidstrap/` | Inter и Selawik (все начертания) |
| `bin/settings-menu` | TUI-центр настроек: монитор (режим, герцовка, поворот), громкость и т.д. |
| `docs/screenshare-flip-fix.md` | фикс перевёрнутого экрана при шеринге на повёрнутом мониторе |
| `install.sh` | установщик (см. ниже) |
| `scripts/fix-sway-nvidia.sh` | маленький фикс: добавляет `SWAY_UNSUPPORTED_GPU=true` в `/etc/environment`, чтобы sway 1.12+ не показывал ошибку про проприетарный драйвер NVIDIA; запускается отдельно, идемпотентен |
| `scripts/make-release.sh` | сборка артефактов релиза из тега: `dotfiles-<версия>.tar.gz` + само-распаковывающийся `dotfiles-installer.sh` |

---

## Установка

**Способ 1 — одной командой (без git):** скопируйте и запустите

```bash
curl -fsSL -o dotfiles-installer.sh https://github.com/sqwuzze/dotfiles/releases/latest/download/dotfiles-installer.sh && bash dotfiles-installer.sh
```

Инсталлятор сам скачает-распакует репозиторий в `~/.local/share/dotfiles`
(**эту папку не удалять** — на неё симлинки конфиги) и запустит `install.sh`.
Файл инсталлятора также лежит в [последнем релизе](https://github.com/sqwuzze/dotfiles/releases/latest)
(кнопка *Assets*) — можно скачать его вручную и запустить `bash dotfiles-installer.sh`.
Только посмотреть содержимое без установки: `bash dotfiles-installer.sh --extract-only`.

**Способ 2 — git:**

```bash
git clone https://github.com/sqwuzze/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh
```

**Способ 3 — архив релиза:** скачайте `dotfiles-<версия>.tar.gz` из
[релизов](https://github.com/sqwuzze/dotfiles/releases), распакуйте и
запустите `./install.sh` в получившейся папке.

Что делает `install.sh`:

1. ставит пакеты через `pacman` (sway, waybar, mako, wofi, foot, wl-clipboard,
   cliphist, grim/slurp, PipeWire, NetworkManager, порталы, шрифты и т.д.);
2. бэкапит существующие `~/.config/<имя>` в `*.bak-<дата>` и ставит симлинки
   на файлы из репозитория;
3. копирует fish-конфиг (промпт + fastfetch) в `~/.config/fish` пофайлово;
4. линкует `bin/settings-menu` в `~/.local/bin` и шрифты voidstrap в
   `~/.local/share/fonts`;
5. включает `NetworkManager`, `bluetooth` и пользовательские юниты PipeWire.

После установки: перезайти в сессию (или запустить `sway` из tty).

**Важно:** установщик рассчитан на Arch/CachyOS (`pacman`). На других
дистрибутивах он не подойдёт — см. раздел
**[Установка на другие дистрибутивы](#установка-на-другие-дистрибутивы)**
(и помни про дисклеймер вверху).

Не ставится автоматически (вручную, по вкусу):

| Приложение | Как |
|---|---|
| Vesktop | `paru -S vesktop-bin` или `flatpak install flathub dev.vencord.Vesktop` |
| Discord  | `paru -S discord` или flatpak |
| OBS, Steam, остальное | по вкусу |

Кнопки в waybar вызывают `vesktop` и `nautilus` — без них кнопка просто
ничего не сделает (не ошибка).

---

## Установка на другие дистрибутивы

`install.sh` работает **только на Arch/CachyOS**: он проверяет наличие
`pacman` и выходит с ошибкой, если того нет. На других дистрибутивах
порядок тот же, но вручную — в три шага: пакеты → конфиги → сервисы.
**Ничего из этого не тестировалось** (см. дисклеймер вверху).

### Шаг 1 — пакеты

Соответствие имён для основных дистрибутивов. Таблица — ориентир, а не
гарантия: точные имена смотрите через `apt search <имя>` / `dnf search <имя>`
в своей версии системы.

| Arch (pacman) | Ubuntu/Debian (apt) | Fedora (dnf) |
|---|---|---|
| `sway` `waybar` `mako` `wofi` `fuzzel` `foot` | так же | так же |
| `wl-clipboard` `cliphist` `grim` `slurp` | так же | так же |
| `brightnessctl` `wlr-randr` `wdisplays` | так же | так же |
| `pipewire` `pipewire-alsa` `pipewire-pulse` `wireplumber` | так же | так же |
| `networkmanager` `bluez` | так же | так же |
| `network-manager-applet` | `network-manager-gnome` | `network-manager-applet` |
| `xdg-desktop-portal` `xdg-desktop-portal-wlr` | так же | так же |
| `xorg-xwayland` | `xwayland` | `xorg-x11-server-Xwayland` |
| `python-gobject` | `python3-gi` | `python3-gobject` |
| `noto-fonts` `noto-fonts-cjk` `noto-fonts-emoji` | `fonts-noto` `fonts-noto-cjk` `fonts-noto-color-emoji` | `google-noto-*` (`dnf search noto`) |
| `ttf-jetbrains-mono-nerd` | **нет в репозиториях**: скачайте [JetBrainsMono Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases) в `~/.local/share/fonts` | так же: официального пакета нет, качайте с GitHub releases |
| `nautilus` `btop` `git` `unzip` `zip` | так же | так же |
| `pulsemixer` | `pulsemixer` | **нет в официальных репозиториях**: snap или одиночный Python-файл с [GitHub](https://github.com/GeorgeFilipkin/pulsemixer) |

### Шаг 2 — конфиги

Ровно то же, что делает `install.sh`, только вручную (можно проще —
копировать вместо симлинков, если не хотите связывать `~/.config`
с клоном репозитория):

```bash
cd ~/dotfiles

# конфиги: бэкап существующих + симлинки каталогов
for cfg in sway waybar mako wofi fuzzel fontconfig; do
    if [ -e ~/.config/$cfg ] && [ ! -L ~/.config/$cfg ]; then
        mv ~/.config/$cfg ~/.config/$cfg.bak-$(date +%Y%m%d-%H%M%S)
    fi
    ln -sfn ~/dotfiles/.config/$cfg ~/.config/$cfg
done

# fish — пофайлово: в ~/.config/fish живут плагины fisher/nvm
# и история шелла, подменять весь каталог нельзя
mkdir -p ~/.config/fish/functions
for f in config.fish colors.fish fish_plugins functions/fish_prompt.fish functions/unimatrix.fish; do
    install -Dm644 ~/dotfiles/.config/fish/$f ~/.config/fish/$f
done

# скрипт настроек и шрифты
mkdir -p ~/.local/bin ~/.local/share/fonts
ln -sfn ~/dotfiles/bin/settings-menu ~/.local/bin/settings-menu
ln -sfn ~/dotfiles/fonts/voidstrap ~/.local/share/fonts/voidstrap
fc-cache -f ~/.local/share/fonts
```

### Шаг 3 — сервисы (одинаковы везде)

```bash
sudo systemctl enable --now NetworkManager bluetooth
systemctl --user enable --now pipewire pipewire-pulse wireplumber
```

### Нюансы версий

- **waybar 0.15+**: в конфиге используются drawer-группы — они требуют
  свежего waybar. На старых дистрибутивах (например, Ubuntu 22.04/24.04)
  панель может не запуститься: либо обновите waybar, либо уберите блоки
  `drawer` из `.config/waybar/config`.
- **sway**: нужна достаточно свежая версия. На NVIDIA с проприетарным
  драйвером — `sway --unsupported-gpu`.
- **fish**: ставится из репозитория любого дистрибутива (`apt install fish`
  / `dnf install fish`); промпт и fastfetch заработают сразу.
- **шрифты voidstrap** (Inter/Selawik) из репозиторов не ставятся — они
  лежат в `fonts/` этого репозитория, шаг 2 их подключает.

### Прочие дистрибутивы (openSUSE, Gentoo, NixOS, …)

Принцип тот же: ищите пакеты через поиск вашего пакетного менеджера
(большинство названий совпадают с Arch), конфиги копируйте вручную,
сервисы — через `systemctl`. Какую-либо поддержку или тестирование
на них нет — используйте на свой страх и риск.

---

## Обновление

```bash
cd ~/dotfiles && git pull
# проверить конфиг sway, не применяя его:
sway -C -c ~/.config/sway/config; echo "exit: $?"   # 0 = конфиг валиден
# перечитать конфиг sway: $mod+Shift+c
# перезапустить waybar: pkill waybar
```

`sway -C` — официальный валидатор конфига. На NVIDIA даже у валидного
конфига печатается ERROR-строка «Proprietary Nvidia drivers are in use» —
смотрим на **код возврата**, а не на строки. Если валидатор ругается —
сначала поправь конфиг, потом reload.

После изменений fish-конфигов: снова запусти `./install.sh` (он копирует
файлы) или скопируй вручную, затем `exec fish` или новое окно терминала.

---

## Кастомизация

- **Цвета промпта** — `.config/fish/colors.fish`: четыре переменные
  (hex без `#`), вся палитра от туда.
- **Строение промпта** — `.config/fish/functions/fish_prompt.fish`: две
  строки, powerline-сегменты, рамка `━`.
- **Панели** — `.config/waybar/config` (JSON): модули, drawer-группы,
  разделители; внешний вид — `style.css`.
- **Хоткеи** — `.config/sway/config`, блок «Key bindings».
- **Монитор** — привязок к конкретным моделям в репозитории нет: sway сам
  берёт предпочтительный режим каждого выхода. Режим/частоту/поворот меняйте
  на живой сессии — `$mod+F2` → «Монитор» (или `wlr-randr` вручную). Чтобы
  настройка держалась после перезагрузки (например, физически перевёрнутый
  монитор), создайте `~/.config/sway/config.local` — он подключается в конце
  конфига sway и не попадает в git (`.gitignore`):

  ```
  output <имя> mode 1920x1080@120Hz
  exec_always wlr-randr --output <имя> --transform 180
  ```

  Имена выходов — `swaymsg -t get_outputs` или `wlr-randr`.
- **Пути** — нигде нет hardcoded-путей вида `/home/<имя>`: всё через `$HOME`
  и `~`, после клонирования ничего править не нужно.
- **fish — это копия, а не симлинк**: в `~/.config/fish` живут плагины
  fisher/nvm и история шелла, подменять весь каталог нельзя.

---

## Известные нюансы

- **Поворот монитора** — если монитор физически перевёрнут, поворот задаётся
  локально: `~/.config/sway/config.local` (держится после перезагрузки) или
  `$mod+F2` → «Монитор» (до перезагрузки). В самом репозитории привязок к
  конкретным мониторам нет.
- **Шеринг экрана на повёрнутом дисплее**: wlr-screencopy не переносит
  поворот, Electron игнорирует `SPA_META_VideoTransform` — при шеринге
  картинка будет перевёрнута. Подробно и варианты фикса:
  `docs/screenshare-flip-fix.md`.
- **NVIDIA**: проприетарный драйвер официально не поддерживается sway. Если
  система ругается — запускать `sway --unsupported-gpu`. Модуль waybar
  `vram.sh` использует `nvidia-smi` (пакет `nvidia-utils`).
- **Окружение systemd** импортируется инлайн в конфиге sway
  (`import-environment` + `dbus-update-activation-environment`) — нужно для
  порталов и шеринга экрана.
- **waybar 0.15+**: drawer-группы и кастомные модули используются как в
  репозитории; при смене версии конфиг может потребовать правок.

---

## Если что-то не работает (краткая диагностика)

| Симптом | Что проверить |
|---|---|
| sway не стартует из tty | на NVIDIA: `sway --unsupported-gpu`; смотреть вывод в терминале |
| `sway -C` ругается, а sway при этом работает | валидатор может быть строже рантайма: sway стартовал и нормально работал с конфигом, который `sway -C` отвергал. Не надейся на снисходительность — почини конфиг, чтобы валидатор проходил |
| waybar не запускается / панель пустая | запустить `waybar` в терминале — напечатает ошибку; drawer-модули требуют waybar 0.15+ |
| вместо иконок □ и вопросики | не установлен JetBrains Mono Nerd Font (см. таблицу пакетов) |
| `$mod+Shift+v` не открывает историю буфера | установлены ли `wl-clipboard`/`cliphist`; работает ли автозапуск `wl-paste --watch cliphist store` (блок `exec_always` в конфиге sway) |
| `Print` не делает скриншот | установлен ли `grim`; есть ли `~/.config/sway/screenshot.sh` и бит +x |
| fastfetch не появляется | он только в интерактивном fish: `if status is-interactive` в `~/.config/fish/config.fish` |
| промпт сломался после обновления | снова запустить `./install.sh` — fish-файлы копируются пофайлово |
| поворот/частота монитора не применились | проверить `wlr-randr` (имя выхода и текущий режим); постоянные настройки — в `~/.config/sway/config.local` (см. «Кастомизация»), живые — `$mod+F2` → «Монитор» |
| кнопки Vesktop/Проводник молчат | это нормально без `vesktop`/`nautilus` — см. «Установка» |

---

## Где тестировалось

- **CachyOS** (Arch-based) — основной стенд: sway 1.12, waybar 0.15+,
  NVIDIA RTX 5070 Ti.
- **Ubuntu** — историческая родина конфигов. Текущий `install.sh` — только
  pacman (Arch/CachyOS); для Ubuntu и остальных дистрибутивов смотрите
  раздел **[Установка на другие дистрибутивы](#установка-на-другие-дистрибутивы)**.

Другие дистрибутивы и железо **не тестировались**. См. дисклеймер вверху.

---

## Лицензия

MIT — см. [LICENSE](LICENSE).

---

> README написан с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M).