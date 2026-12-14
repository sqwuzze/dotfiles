#!/usr/bin/env bash
# install.sh — установка dotfiles-интерфейса на CachyOS/Arch
#
# Установщик дорабатывался с помощью Claude Code
# (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)
#
#   git clone https://github.com/sqwuzze/dotfiles ~/dotfiles
#   cd ~/dotfiles && ./install.sh
#
# Идемпотентно: существующие конфиги бэкапятся, повторный запуск безопасен.
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

# ---------------------------------------------------------------- пакеты ---

PKGS=(
    # Compositor + панель + уведомления + лаунчеры + терминал
    sway waybar mako wofi fuzzel foot
    # Буфер обмена, скриншоты, инструменты sway
    wl-clipboard cliphist grim slurp
    brightnessctl wlr-randr wdisplays
    # Звук: PipeWire (waybar «pulseaudio» работает через pipewire-pulse)
    pipewire pipewire-alsa pipewire-pulse wireplumber
    # Сеть/Bluetooth
    networkmanager network-manager-applet bluez
    # Порталы (расшаривание экрана, файлы) + XWayland (для Electron/старых X-приложений)
    xdg-desktop-portal xdg-desktop-portal-wlr xorg-xwayland
    # Python D-Bus/Gio — нужен waybar/media.sh
    python-gobject
    # Шрифты
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji
    # Прочее
    nautilus btop pulsemixer git unzip zip
)

if ! command -v pacman >/dev/null 2>&1; then
    echo "!! pacman не найден — этот скрипт для Arch/CachyOS." >&2
    exit 1
fi

echo "==> Устанавливаю пакеты..."
sudo pacman -S --needed -- "${PKGS[@]}" || {
    echo "!! pacman вернул ошибку — возможно, какой-то пакет переименован"
    echo "  или недоступен. Список отсутствующих будет показан в конце."
}

# После установки проверяем каждый пакет и запоминаем недостающие —
# чтобы ошибки не потерялись в выводе pacman.
MISSING_PKGS=()
for p in "${PKGS[@]}"; do
    pacman -Q "$p" >/dev/null 2>&1 || MISSING_PKGS+=("$p")
done

# ---------------------------------------------------------------- конфиг ---

link_config() {
    local name="$1"
    local src="$REPO/.config/$name"
    local dst="$HOME/.config/$name"
    mkdir -p "$HOME/.config"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        local bak
        bak="${dst}.bak-$(date +%Y%m%d-%H%M%S)"
        echo "==> Бэкап $dst -> $bak"
        mv "$dst" "$bak"
    fi
    ln -sfn "$src" "$dst"
    echo "==> $dst -> $src"
}

for cfg in sway waybar mako wofi fuzzel fontconfig; do
    link_config "$cfg"
done

# ------------------------------------------------------------------ fish ----
# fish-конфиг (зелёный промпт CachyOS + fastfetch) копируется пофайлово:
# в ~/.config/fish живут плагины fisher/nvm и история шелла, поэтому
# подменять весь каталог симлинком нельзя.
FISH_FILES=(config.fish colors.fish fish_plugins functions/fish_prompt.fish functions/unimatrix.fish)
for f in "${FISH_FILES[@]}"; do
    src="$REPO/.config/fish/$f"
    dst="$HOME/.config/fish/$f"
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && ! cmp -s "$src" "$dst"; then
        cp -a "$dst" "${dst}.bak-$(date +%Y%m%d-%H%M%S)"
    fi
    install -Dm644 "$src" "$dst"
done
echo "==> fish: промпт CachyOS + fastfetch установлены"

# ------------------------------------------------- скрипты/утилиты в PATH ---

mkdir -p "$HOME/.local/bin"
ln -sfn "$REPO/bin/settings-menu" "$HOME/.local/bin/settings-menu"
echo "==> ~/.local/bin/settings-menu"

# ------------------------------------------------------------- шрифты ------

mkdir -p "$HOME/.local/share/fonts"
ln -sfn "$REPO/fonts/voidstrap" "$HOME/.local/share/fonts/voidstrap"
echo "==> Шрифты voidstrap (Inter/Selawik) + fc-cache"
command -v fc-cache >/dev/null && fc-cache -f "$HOME/.local/share/fonts" || true

# ---------------------------------------------------------------- сервисы ---

echo "==> Включаю сервисы..."
sudo systemctl enable NetworkManager 2>/dev/null || true
sudo systemctl enable bluetooth     2>/dev/null || true
# PipeWire — пользовательские юниты; на свежих Arch включены по умолчанию,
# enable ничего не сломает.
systemctl --user enable pipewire pipewire-pulse wireplumber 2>/dev/null || true

# --------------------------------------------- sway + проприетарный NVIDIA ---
# sway 1.12+ при проприетарном драйвере NVIDIA (nvidia-drm) показывает ошибку
# «Proprietary GPU drivers are not supported by sway» и требует
# --unsupported-gpu или SWAY_UNSUPPORTED_GPU=true. Сам compositor на NVIDIA
# работает нормально (главное — nvidia-drm.modeset=1), поэтому переменная
# просто отключает это предупреждение. /etc/environment читает pam_env — он
# есть в стеке PAM и у greetd, и у tty-логина, так что переменная доедет
# до сессии. Блок идемпотентен.
# Написано с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)

if ! grep -q '^SWAY_UNSUPPORTED_GPU=' /etc/environment 2>/dev/null; then
    echo "==> Добавляю SWAY_UNSUPPORTED_GPU=true в /etc/environment (sway + NVIDIA)"
    sudo tee -a /etc/environment >/dev/null <<'EOF'

# sway 1.12+ показывает ошибку о неподдерживаемых проприетарных драйверах
# при NVIDIA (nvidia-drm); переменная отключает это предупреждение.
SWAY_UNSUPPORTED_GPU=true
EOF
fi

# ----------------------------------------------------------------- PATH ----

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo "!! В PATH нет ~/.local/bin. Добавьте:"
    echo "     bash/zsh: export PATH=\"\$HOME/.local/bin:\$PATH\" в ~/.bashrc / ~/.zshrc"
    echo "     fish:     fish_add_path ~/.local/bin в ~/.config/fish/config.fish"
fi

# --------------------------------------------------------------- итог -----

cat <<'EOF'

Готово. Дальше:
  1. Перезайдите в сессию (или из tty: `sway`).
  2. Если монитор перевёрнут физически — задайте поворот в конфиге sway
     (exec_always wlr-randr --output <имя_выхода> --transform 180).
  3. Обновить конфиг: cd ~/dotfiles && git pull, затем $mod+Shift+c (перезагрузка sway).

Отдельно (не в этом скрипте, см. README):
  - Vesktop: paru -S vesktop-bin   (или flatpak)
  - Discord: paru -S discord       (или flatpak)
EOF

# Если какие-то пакеты не установились — говорим об этом честно и завершаемся с ошибкой.
if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
    echo
    echo "!! Не все пакеты установились. Отсутствуют:"
    for p in "${MISSING_PKGS[@]}"; do
        echo "     - $p"
    done
    echo "  Конфиги установлены, но без этих пакетов часть функций не заработает"
    echo "  (например, waybar — панель, mako — уведомления)."
    echo "  Имя пакета можно найти через: pacman -Ss <часть имени>."
    echo "  Доустановка: sudo pacman -S <имена>."
    exit 1
fi
