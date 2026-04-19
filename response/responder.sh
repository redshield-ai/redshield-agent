#!/bin/bash

ALERT="$1"

if echo "$ALERT" | grep -q "CRITICAL"; then
    echo "[ACTION] Blocking threat locally"

    # Example actions (later enhance)
    pkill -f suspicious_process
fi
