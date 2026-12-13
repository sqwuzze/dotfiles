#!/bin/bash
export LC_NUMERIC=C
READ=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null)
if [ -z "$READ" ]; then
    echo "VRAM N/A"
    exit 0
fi
USED=$(echo "$READ" | awk -F',' '{print $1}')
TOTAL=$(echo "$READ" | awk -F',' '{print $2}')
U=$(awk "BEGIN{printf \"%.1f\", $USED/1024}")
T=$(awk "BEGIN{printf \"%.1f\", $TOTAL/1024}")
printf "VRAM %s/%s G\n" "$U" "$T"
