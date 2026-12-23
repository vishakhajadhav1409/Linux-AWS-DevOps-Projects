#!/usr/bin/env bash
# service_check.sh - Check that a service is running and restart it if it is not.
#
# Usage: sudo ./service_check.sh <service_name>
# Example: sudo ./service_check.sh ssh      (the SSH service is called "ssh" on Ubuntu, "sshd" on RHEL/CentOS)

set -uo pipefail

if [ $# -ne 1 ]; then
    echo "Usage: $0 <service_name>" >&2
    exit 1
fi

SERVICE="$1"
LOG_DIR="$(dirname "$0")/../logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/service_check.log"

log() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"; }

# systemctl is-active exits with 0 only when the service is running.
if systemctl is-active --quiet "$SERVICE"; then
    log "OK: $SERVICE is running."
    exit 0
fi

log "WARNING: $SERVICE is NOT running. Trying to restart..."
if systemctl restart "$SERVICE" 2>>"$LOG_FILE"; then
    sleep 2
    if systemctl is-active --quiet "$SERVICE"; then
        log "RECOVERED: $SERVICE restarted successfully."
        exit 0
    fi
fi

log "FAILED: could not start $SERVICE. Check: systemctl status $SERVICE  and  journalctl -u $SERVICE"
exit 2
