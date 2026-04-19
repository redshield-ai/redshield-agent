#!/bin/bash

LOG="$1"
TYPE="$2"

PROCESS=$(ps aux | head -10)
NETWORK=$(ss -tulnp | head -10)
USERS=$(who)
LAST_LOGINS=$(last | head -5)

ALERT=$(jq -n \
  --arg type "$TYPE" \
  --arg log "$LOG" \
  --arg proc "$PROCESS" \
  --arg net "$NETWORK" \
  --arg users "$USERS" \
  --arg last "$LAST_LOGINS" \
  '{
    type: $type,
    log: $log,
    process_snapshot: $proc,
    network_snapshot: $net,
    users: $users,
    login_history: $last,
    timestamp: now
  }')

./engine/scorer.sh "$ALERT"
