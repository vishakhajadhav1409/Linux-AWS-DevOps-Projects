#!/usr/bin/env bash
# log_monitor.sh - Scan a log file for failed logins and errors.
#
# Usage: ./log_monitor.sh [logfile]
#   Default log file: /var/log/auth.log (Ubuntu/Debian) or /var/log/secure (RHEL/CentOS).
#   Try the demo:     ./log_monitor.sh sample_logs/auth.log.sample

set -uo pipefail

# Pick the log file: argument first, then the usual system locations.
if [ $# -ge 1 ]; then
    LOG="$1"
elif [ -r /var/log/auth.log ]; then
    LOG=/var/log/auth.log
elif [ -r /var/log/secure ]; then
    LOG=/var/log/secure
else
    echo "No readable log file found. Pass one as an argument (try the sample log)." >&2
    exit 1
fi

if [ ! -e "$LOG" ]; then
    echo "File not found: $LOG" >&2
    exit 1
fi
if [ ! -r "$LOG" ]; then
    echo "Cannot read $LOG (try with sudo)." >&2
    exit 1
fi

echo "Scanning: $LOG"
echo "----------------------------------------------"

# grep -c counts matching lines. -i makes the search case-insensitive.
failed=$(grep -ci "failed password" "$LOG")
invalid=$(grep -ci "invalid user" "$LOG")
errors=$(grep -ci "error" "$LOG")

echo "Failed password attempts : $failed"
echo "Invalid user attempts    : $invalid"
echo "Lines containing 'error' : $errors"
echo

echo "--- Top source IPs of failed logins ---"
# Pull the IP after the word "from", count each one, show the highest first.
grep -i "failed password" "$LOG" \
    | grep -oE "from [0-9]{1,3}(\.[0-9]{1,3}){3}" \
    | awk '{print $2}' \
    | sort | uniq -c | sort -rn | head -5

echo
echo "--- Last 5 error lines ---"
grep -i "error" "$LOG" | tail -n 5

# A simple alert: many failed logins can mean a brute-force attempt.
if [ "$failed" -ge 5 ]; then
    echo
    echo "ALERT: $failed failed logins found. Check the IPs above."
fi
