#!/bin/bash

AUTH_LOG="/var/log/auth.log"
SYS_LOG="/var/log/syslog"

tail -F "$AUTH_LOG" "$SYS_LOG"
