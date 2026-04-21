#!/bin/bash

AUTH_LOG="/var/log/auth.log"
SYS_LOG="/var/log/syslog"

if [ -f "$AUTH_LOG" ] || [ -f "$SYS_LOG" ]; then
    # Use tail if logs exist
    tail -F "$AUTH_LOG" "$SYS_LOG" 2>/dev/null
else
    # Fallback to journalctl if files don't exist
    echo "[!] Log files not found. Falling back to journalctl..." >&2
    journalctl -f -n 0
fi
