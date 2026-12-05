#!/bin/bash
# Tells the owner the preflight is done: prints the banner, shows a notification,
# says the sentence once in full, then starts the alarm of the skill
# mock-get-back-to-computer for up to 10 minutes.
# Usage: you-can-go.sh "PROJECT VERSION"
dir=$(cd "$(dirname "$0")" && pwd)
title="${1:-Claude Code}"
msg="Preflight done. You can go now."
cat "$dir/banner.txt"
osascript -e 'on run argv' -e 'display notification "You can go now" with title (item 1 of argv) sound name "Glass"' -e 'end run' "$title" >/dev/null 2>&1
# Said to the end before the alarm starts: a key press or a mouse move stops the
# alarm, so typing in another window must not hide the sentence.
say "$msg"
# The alarm repeats the sentence until two quick key presses, a mouse shake, a
# prompt, or 10 minutes. Without that skill beside this one, the sentence above
# is the only call.
alarm="$dir/../mock-get-back-to-computer/assets/alarm-start.sh"
if [ -x "$alarm" ]; then "$alarm" "$msg" 10 >/dev/null 2>&1; fi
exit 0
