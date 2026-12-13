#!/bin/bash
export LC_NUMERIC=C
TOTAL=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
AVAIL=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
if [ -z "$TOTAL" ] || [ "$TOTAL" = "0" ]; then
    echo '{"text": "RAM N/A"}'
    exit 0
fi
USED=$((TOTAL - AVAIL))
U=$(awk "BEGIN{printf \"%.1f\", $USED/1048576}")
T=$(awk "BEGIN{printf \"%.1f\", $TOTAL/1048576}")
PCT=$(awk "BEGIN{printf \"%.0f\", $USED*100/$TOTAL}")
if [ "$PCT" -gt 80 ]; then
    printf '{"text": "RAM %s/%s G", "class": "high"}\n' "$U" "$T"
else
    printf '{"text": "RAM %s/%s G"}\n' "$U" "$T"
fi
