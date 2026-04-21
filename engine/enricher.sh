#!/bin/bash

LOG="$1"
TYPE="$2"

PROCESS=$(ps aux | head -10)
NETWORK=$(ss -tulnp | head -10)
USERS=$(who)
LAST_LOGINS=$(last | head -5)

AGENT_NAME=$(hostname)
DEST_IP=$(hostname -I | awk '{print $1}')
SOURCE_IP=$(echo "$LOG" | grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b" | head -1)
if [ -z "$SOURCE_IP" ]; then
    SOURCE_IP="127.0.0.1"
fi

case "$TYPE" in
    "bruteforce")
        RULE_ID="5710"
        RULE_DESC="SSH brute-force detected"
        ;;
    "privilege_escalation")
        RULE_ID="5402"
        RULE_DESC="Successful sudo to root"
        ;;
    "ssh_activity")
        RULE_ID="5711"
        RULE_DESC="Suspicious SSH activity"
        ;;
    "cron_activity")
        RULE_ID="5301"
        RULE_DESC="Cron job persistence detected"
        ;;
    *)
        RULE_ID="100001"
        RULE_DESC="General security event"
        ;;
esac

ENRICHED_LOG="Event: $LOG
---
Process Snapshot:
$PROCESS
---
Network Snapshot:
$NETWORK
---
Users: $USERS
---
Login History: $LAST_LOGINS"

USER_NAME=$(echo "$LOG" | grep -oP "(for|user|user=) \K\S+" | sed 's/[,;]//g' | head -1)
if [ -z "$USER_NAME" ]; then
    USER_NAME="unknown"
fi

ALERT=$(jq -n \
  --arg rid "$RULE_ID" \
  --arg rdesc "$RULE_DESC" \
  --arg sip "$SOURCE_IP" \
  --arg dip "$DEST_IP" \
  --arg aname "$AGENT_NAME" \
  --arg uname "$USER_NAME" \
  --arg flog "$ENRICHED_LOG" \
  --arg type "$TYPE" \
  '{
    rule_id: $rid,
    rule_description: $rdesc,
    source_ip: $sip,
    dest_ip: $dip,
    agent_name: $aname,
    user_name: $uname,
    full_log: $flog,
    type: $type
  }')

./engine/scorer.sh "$ALERT"
