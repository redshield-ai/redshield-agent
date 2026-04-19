#!/bin/bash

ALERT="$1"

if echo "$ALERT" | grep -q "privilege_escalation"; then
    SEVERITY="CRITICAL"
elif echo "$ALERT" | grep -q "bruteforce"; then
    SEVERITY="HIGH"
else
    SEVERITY="MEDIUM"
fi

echo "$ALERT" | jq --arg sev "$SEVERITY" '.severity=$sev' \
> /tmp/alert.json

./alerts/builder.sh /tmp/alert.json
