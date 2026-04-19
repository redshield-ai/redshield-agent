#!/bin/bash

LOG="$1"

echo "$LOG" | grep -E "Failed password|sudo|session|cron|sshd" >/dev/null

if [ $? -ne 0 ]; then
    exit 0
fi

./engine/detector.sh "$LOG"
