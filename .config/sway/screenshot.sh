#!/bin/bash
TMPFILE=$(mktemp /tmp/screenshot_XXXXXX.png)
grim -t png "$TMPFILE"
sleep 0.2
wl-copy --type image/png < "$TMPFILE"
rm "$TMPFILE"
