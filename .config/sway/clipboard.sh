#!/usr/bin/env bash
# История буфера обмена: выбрать запись (cliphist) и скопировать в буфер
cliphist list | wofi --dmenu --prompt "Буфер обмена: " | cliphist decode | wl-copy
