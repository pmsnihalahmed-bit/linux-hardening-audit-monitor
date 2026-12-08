#!/usr/bin/env bash
set -euo pipefail

DISK_LIMIT=80
MEM_LIMIT=85
SSH_FAIL_LIMIT=3

ISSUES=0

# 1. Check root disk usage
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -ge "$DISK_LIMIT" ]; then
    logger -t sys-monitor "WARNING: Root disk usage at ${DISK_USAGE}%"
    ISSUES=$((ISSUES + 1))
fi

# 2. Check Memory usage
MEM_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')
if [ "$MEM_USAGE" -ge "$MEM_LIMIT" ]; then
    logger -t sys-monitor "WARNING: Memory usage at ${MEM_USAGE}%"
    ISSUES=$((ISSUES + 1))
fi

# 3. Check core security services
for svc in ssh ufw fail2ban; do
    if ! systemctl is-active --quiet "$svc"; then
        logger -t sys-monitor "CRITICAL: ${svc} service is down"
        ISSUES=$((ISSUES + 1))
    fi
done

# 4. Check failed SSH logins in last 10 minutes
FAILED_SSH=$(journalctl -u ssh --since "10 minutes ago" 2>/dev/null | grep -c "Failed password" || true)
if [ "$FAILED_SSH" -ge "$SSH_FAIL_LIMIT" ]; then
    logger -t sys-monitor "ALERT: ${FAILED_SSH} failed SSH logins in last 10 minutes"
    ISSUES=$((ISSUES + 1))
fi

# 5. Log healthy summary if no issues were found
if [ "$ISSUES" -eq 0 ]; then
    logger -t sys-monitor "INFO: System healthy (Disk: ${DISK_USAGE}%, Mem: ${MEM_USAGE}%, Failed SSH: ${FAILED_SSH})"
fi
