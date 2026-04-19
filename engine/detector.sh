#!/bin/bash

LOG="$1"

# Brute force
echo "$LOG" | grep -q "Failed password" && \
    ./engine/enricher.sh "$LOG" "bruteforce"

# Privilege escalation
echo "$LOG" | grep -q "sudo:" && \
    ./engine/enricher.sh "$LOG" "privilege_escalation"

# SSH suspicious activity
echo "$LOG" | grep -q "sshd" && \
    ./engine/enricher.sh "$LOG" "ssh_activity"

# Cron persistence
echo "$LOG" | grep -q "CRON" && \
    ./engine/enricher.sh "$LOG" "cron_activity"
