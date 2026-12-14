#!/usr/bin/env bash
# battery.sh — модуль батареи для waybar (актуально для ноутбуков).
# На десктопе (нет /sys/class/power_supply/BAT*) модуль скрывается через
# условие "exec-if" в waybar/config — этот скрипт на всякий случай тоже
# выходит с ошибкой и ничего не печатает.
# Вывод: JSON для waybar — text (иконка + заряд), tooltip, class (цвет в style.css).
#
# Написано с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)
set -eu

BAT=""
for d in /sys/class/power_supply/BAT*; do
    if [ -d "$d" ]; then
        BAT="$d"
        break
    fi
done
# Батареи нет — выходим с ошибкой (модуль скрывается exec-if'ом в config)
[ -n "$BAT" ] || exit 1

CAP=$(cat "$BAT/capacity" 2>/dev/null || echo 0)
case "$CAP" in
    ''|*[!0-9]*) CAP=0 ;;
esac
ST=$(cat "$BAT/status" 2>/dev/null || echo "Unknown")

# Иконки — простые emoji (есть в любого современном emoji-шрифте, не □)
ICON="🔋"
CLASS="discharging"
case "$ST" in
    Charging)
        ICON="⚡"
        CLASS="charging"
        ;;
    Full)
        ICON="🔌"
        CLASS="full"
        ;;
    Discharging)
        if [ "$CAP" -le 20 ]; then
            CLASS="low"
        fi
        ;;
esac

printf '{"text": "%s %s%%", "tooltip": "Батарея: %s%% (%s)", "class": "%s"}\n' \
    "$ICON" "$CAP" "$CAP" "$ST" "$CLASS"