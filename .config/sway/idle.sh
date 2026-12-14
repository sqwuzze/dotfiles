#!/usr/bin/env bash
# idle.sh — блокировка экрана и сон мониторов для sway (swayidle + swaylock).
# Запускается из конфига sway (exec_always в блоке «Idle configuration»).
# Молча выходит, если:
#   - swayidle или swaylock не установлены (пакеты не ставились);
#   - существует файл-отключка ~/.config/sway/no-idle.conf
#     (создай: touch ~/.config/sway/no-idle.conf — и автоблокировки не будет).
# Таймауты: 300 с простоя — блокировка; 600 с — гасим мониторы (любое
# движение — включаем обратно); перед сном — блокировка.
# Ручная блокировка в любой момент: $mod+Shift+x.
#
# Написано с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)
set -eu

if [ -e "$HOME/.config/sway/no-idle.conf" ]; then
    exit 0
fi

command -v swayidle >/dev/null 2>&1 || exit 0
command -v swaylock >/dev/null 2>&1 || exit 0

# Цвет фона блокировки — под цвет панелей waybar (rgba(22,22,25) ≈ #161619).
exec swayidle -w \
    timeout 300 'swaylock -f -c 161619' \
    timeout 600 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' \
    before-sleep 'swaylock -f -c 161619'