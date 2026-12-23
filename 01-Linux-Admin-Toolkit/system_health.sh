#!/usr/bin/env bash
# system_health.sh - Quick health report of a Linux server.
# Shows uptime, load, memory, disk usage and the top memory-hungry processes.
# Prints a WARNING when disk or memory usage crosses a threshold.
#
# Usage: ./system_health.sh            (uses default thresholds)
#        DISK_LIMIT=70 MEM_LIMIT=75 ./system_health.sh

# Stop on unset variables and on errors inside pipes.
set -uo pipefail

DISK_LIMIT="${DISK_LIMIT:-80}"   # warn if disk usage % is above this
MEM_LIMIT="${MEM_LIMIT:-80}"     # warn if memory usage % is above this

# Keep logs next to the project, in a "logs" folder.
LOG_DIR="$(dirname "$0")/../logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/health.log"

report() {
    echo "=============================================="
    echo " System Health Report - $(date '+%Y-%m-%d %H:%M:%S')"
    echo "=============================================="
    echo "Hostname : $(hostname)"
    echo "Uptime   : $(uptime -p)"
    echo "Load avg : $(cut -d' ' -f1-3 /proc/loadavg)  (1, 5, 15 min)"
    echo "CPU cores: $(nproc)"
    echo

    echo "--- Memory ---"
    free -h
    # Memory used % = used / total * 100
    mem_used=$(free | awk '/^Mem:/ {printf "%d", $3/$2*100}')
    echo "Memory used: ${mem_used}%"
    if [ "$mem_used" -ge "$MEM_LIMIT" ]; then
        echo "WARNING: memory usage is above ${MEM_LIMIT}%"
    fi
    echo

    echo "--- Disk (/) ---"
    df -h /
    # Disk used % of the root filesystem, without the % sign.
    disk_used=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')
    if [ "$disk_used" -ge "$DISK_LIMIT" ]; then
        echo "WARNING: disk usage is ${disk_used}% (limit ${DISK_LIMIT}%)"
    fi
    echo

    echo "--- Top 5 processes by memory ---"
    ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | head -n 6
    echo
}

# Show on screen and also append to the log file.
report | tee -a "$LOG_FILE"
