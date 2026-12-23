#!/usr/bin/env bash
# user_manage.sh - Add, remove and list Linux users with correct permissions.
# Must be run as root (use sudo).
#
# Usage:
#   sudo ./user_manage.sh add <username> <group>
#   sudo ./user_manage.sh delete <username>
#   sudo ./user_manage.sh list

set -euo pipefail

# $EUID is the user id of whoever runs the script. 0 means root.
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root: sudo $0 $*" >&2
    exit 1
fi

cmd="${1:-}"

case "$cmd" in
    add)
        user="${2:-}"; group="${3:-}"
        if [ -z "$user" ] || [ -z "$group" ]; then
            echo "Usage: $0 add <username> <group>" >&2; exit 1
        fi
        if id "$user" >/dev/null 2>&1; then
            echo "User '$user' already exists."; exit 1
        fi
        # Create the group only if it is not there yet.
        getent group "$group" >/dev/null || groupadd "$group"
        # -m creates the home folder, -g sets the main group, -s sets the shell.
        useradd -m -g "$group" -s /bin/bash "$user"
        # 750 = owner full access, group can read/enter, others nothing.
        chmod 750 "/home/$user"
        echo "Created user '$user' in group '$group' (home permissions 750)."
        id "$user"
        ;;
    delete)
        user="${2:-}"
        if [ -z "$user" ]; then echo "Usage: $0 delete <username>" >&2; exit 1; fi
        if ! id "$user" >/dev/null 2>&1; then
            echo "User '$user' does not exist."; exit 1
        fi
        userdel -r "$user"       # -r also removes the home folder
        echo "Deleted user '$user' and their home folder."
        ;;
    list)
        # Normal users have a user id of 1000 or more and a real login shell.
        echo "Regular users (UID >= 1000):"
        awk -F: '$3 >= 1000 && $1 != "nobody" && $7 !~ /nologin|false/ {printf "  %-15s uid=%s home=%s shell=%s\n", $1, $3, $6, $7}' /etc/passwd
        ;;
    *)
        echo "Usage: $0 {add <username> <group> | delete <username> | list}" >&2
        exit 1
        ;;
esac
