#!/bin/bash
# Tells the owner the preflight is done: prints the banner, shows a notification, speaks.
# Usage: you-can-go.sh "PROJECT VERSION"
dir=$(cd "$(dirname "$0")" && pwd)
title="${1:-Claude Code}"
cat "$dir/banner.txt"
osascript -e 'on run argv' -e 'display notification "You can go now" with title (item 1 of argv) sound name "Glass"' -e 'end run' "$title" >/dev/null 2>&1
say "Preflight done. You can go now."
