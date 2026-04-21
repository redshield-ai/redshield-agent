#!/bin/bash

ALERT="$1"
TYPE=$(echo "$ALERT" | jq -r '.type')

if [ "$TYPE" == "privilege_escalation" ]; then
    SEVERITY=14
elif [ "$TYPE" == "bruteforce" ]; then
    SEVERITY=12
else
    SEVERITY=7
fi

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

echo "$ALERT" | jq --argjson sev "$SEVERITY" --arg ts "$TIMESTAMP" \
'.severity=$sev | .timestamp=$ts | del(.type)' \
> /tmp/alert.json

./alerts/builder.sh /tmp/alert.json
