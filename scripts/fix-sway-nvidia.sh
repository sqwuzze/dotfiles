#!/usr/bin/env bash
# fix-sway-nvidia.sh — убрать ошибку sway «Proprietary GPU drivers are not
# supported by sway» при проприетарном драйвере NVIDIA.
#
# sway 1.12+ показывает эту ошибку при DRM-драйвере nvidia-drm и требует
# --unsupported-gpu или SWAY_UNSUPPORTED_GPU=true. Сам compositor на NVIDIA
# работает нормально (главное — включён nvidia-drm.modeset=1), поэтому
# скрипт просто идемпотентно добавляет SWAY_UNSUPPORTED_GPU=true в
# /etc/environment. Файл читает pam_env — он есть в стеке PAM и у greetd,
# и у tty-логина, так что переменная доедет до сессии.
#
# Запуск: ./scripts/fix-sway-nvidia.sh   (один раз спросит пароль sudo)
# Потом выйди из сессии и зайди снова (или перезагрузись).
#
# Написано с помощью Claude Code (модель: unsloth/Qwen4-35B-A3B-GGUF, UD-Q4_K_M)
set -euo pipefail

ENV_FILE=/etc/environment
KEY='SWAY_UNSUPPORTED_GPU'

if grep -q "^${KEY}=" "$ENV_FILE" 2>/dev/null; then
    echo "==> ${KEY} уже задан в ${ENV_FILE} — ничего не делаю."
    exit 0
fi

echo "==> Добавляю ${KEY}=true в ${ENV_FILE} (нужен sudo)..."
sudo tee -a "$ENV_FILE" >/dev/null <<'EOF'

# sway 1.12+ показывает ошибку о неподдерживаемых проприетарных драйверах
# при NVIDIA (nvidia-drm); переменная отключает это предупреждение.
SWAY_UNSUPPORTED_GPU=true
EOF

if grep -q "^${KEY}=true" "$ENV_FILE"; then
    echo "==> Готово. Перезайди в сессию (или перезагрузись) — ошибка не появится."
else
    echo "!! Не получилось записать ${ENV_FILE}" >&2
    exit 1
fi