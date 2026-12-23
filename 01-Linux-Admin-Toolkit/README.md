# Linux Admin Toolkit

A small set of Bash scripts for everyday Linux server administration: health monitoring, log checking, backups, user management and service checks. Built and tested on Ubuntu.

## Features

| Script | What it does | Linux concepts used |
|---|---|---|
| `scripts/system_health.sh` | Reports uptime, load, memory, disk and top processes; warns above a threshold | `uptime`, `free`, `df`, `ps`, `/proc/loadavg`, `awk` |
| `scripts/log_monitor.sh` | Counts failed logins and errors, shows top source IPs, raises an alert | `grep`, `sort`, `uniq`, `awk`, `/var/log/auth.log` |
| `scripts/backup.sh` | Creates a date-stamped `.tar.gz` backup and keeps only the newest N | `tar`, `date`, `ls -t`, `rm` |
| `scripts/user_manage.sh` | Adds, deletes and lists users with safe home-folder permissions | `useradd`, `userdel`, `groupadd`, `chmod`, `/etc/passwd` |
| `scripts/service_check.sh` | Checks a service and restarts it if it is down | `systemctl`, exit codes |

## Requirements

- Ubuntu / Debian (works on other distros with small changes, for example the log path `/var/log/secure` on RHEL/CentOS)
- Bash 4+
- `sudo` access for `user_manage.sh` and `service_check.sh`

## Getting started

```bash
git clone https://github.com/vishakhajadhav1409/linux-admin-toolkit.git
cd linux-admin-toolkit
chmod +x scripts/*.sh
```

## Usage

```bash
# 1. System health report (saved to logs/health.log)
./scripts/system_health.sh
DISK_LIMIT=70 MEM_LIMIT=75 ./scripts/system_health.sh     # custom thresholds

# 2. Scan a log file (use the sample log to try it)
./scripts/log_monitor.sh sample_logs/auth.log.sample
sudo ./scripts/log_monitor.sh                              # real /var/log/auth.log

# 3. Backup a folder, keep the newest 7 backups
./scripts/backup.sh /etc ~/backups
KEEP=3 ./scripts/backup.sh ~/projects ~/backups

# 4. User management (needs root)
sudo ./scripts/user_manage.sh add devuser devteam
sudo ./scripts/user_manage.sh list
sudo ./scripts/user_manage.sh delete devuser

# 5. Service check (needs root to restart)
sudo ./scripts/service_check.sh ssh
```

## Automation with cron

See [`crontab.example`](crontab.example). To install the jobs:

```bash
crontab -e      # then paste the lines from crontab.example (fix the project path)
crontab -l      # confirm they are saved
```

## Project structure

```
linux-admin-toolkit/
├── scripts/
│   ├── system_health.sh
│   ├── log_monitor.sh
│   ├── backup.sh
│   ├── user_manage.sh
│   └── service_check.sh
├── sample_logs/auth.log.sample    # fake SSH log for testing log_monitor.sh
├── crontab.example
└── README.md
```

## Example output

`./scripts/log_monitor.sh sample_logs/auth.log.sample`

```
Scanning: sample_logs/auth.log.sample
----------------------------------------------
Failed password attempts : 12
Invalid user attempts    : 14
Lines containing 'error' : 2

--- Top source IPs of failed logins ---
      5 203.0.113.45
      4 192.0.2.77
      3 198.51.100.23
...
ALERT: 12 failed logins found. Check the IPs above.
```

## What I learned

- Writing safe Bash scripts (`set -uo pipefail`, argument checks, exit codes)
- Reading system state from `/proc`, `/etc/passwd` and `/var/log`
- Managing users, groups and file permissions
- Scheduling routine maintenance with cron
- Monitoring services with `systemctl`

## Author

Vishakha Jadhav - [GitHub](https://github.com/vishakhajadhav1409) | [LinkedIn](https://linkedin.com/in/vishakha-jadhav-a12702286)
