#!/usr/bin/env bash
# backup.sh - Create a compressed, date-stamped backup of a folder.
# Keeps only the newest N backups (default 7) so the disk does not fill up.
#
# Usage: ./backup.sh <source_dir> [backup_dir]
# Example: ./backup.sh /etc /home/ubuntu/backups

set -euo pipefail

KEEP="${KEEP:-7}"   # how many backups to keep

if [ $# -lt 1 ]; then
    echo "Usage: $0 <source_dir> [backup_dir]" >&2
    exit 1
fi

SRC="${1%/}"                                   # remove a trailing slash
DEST="${2:-$(dirname "$0")/../backups}"        # default: ../backups

if [ ! -d "$SRC" ]; then
    echo "Error: source folder '$SRC' does not exist." >&2
    exit 1
fi

mkdir -p "$DEST"

NAME="$(basename "$SRC")"
STAMP="$(date +%Y%m%d_%H%M%S)"
FILE="$DEST/${NAME}_${STAMP}.tar.gz"

# c = create, z = gzip, f = file name. -C goes to the parent folder first,
# so the archive stores relative paths instead of full ones.
tar -czf "$FILE" -C "$(dirname "$SRC")" "$NAME"
echo "$(date '+%F %T') Backup created: $FILE ($(du -h "$FILE" | cut -f1))"

# Delete the oldest backups of this folder, keep the newest $KEEP.
# ls -t sorts by time (newest first); tail skips the first $KEEP entries.
ls -1t "$DEST"/"${NAME}"_*.tar.gz 2>/dev/null | tail -n +"$((KEEP + 1))" | while read -r old; do
    rm -f -- "$old"
    echo "$(date '+%F %T') Removed old backup: $old"
done
