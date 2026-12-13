#!/bin/sh
while true; do
  for f in '|' '/' '-' "\\"; do
    printf '%s\n' "$f" || exit 0
    sleep 0.2
  done
done
