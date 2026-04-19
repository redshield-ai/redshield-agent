#!/bin/bash

ALERT_FILE="$1"

cp "$ALERT_FILE" /tmp/final_alert.json

python3 client/client.py /tmp/final_alert.json
