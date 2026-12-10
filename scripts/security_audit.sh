#!/bin/bash

score=0

if [ "$EUID" -ne 0 ]; then
	echo "please run with sudo: sudo $0"
	exit 1
fi

echo "--- Linux Security Audit ---"

if sudo sshd -T | grep -qi "^permitrootlogin no$"; then
	echo "[PASS] SSH root login disabled"
	((score++))
else
	echo "[FAIL] SSH root login enabled"
fi

if sudo ufw status | grep -q "Status: active"; then
	echo "[PASS] UFW firewall active"
	((score++))
else
	echo "[FAIL] UFW firewall inactive"
fi

if systemctl is-active --quiet fail2ban; then
	echo "[PASS] Fail2ban running"
	((score++))
else
	echo "[FAIL] Fail2ban stopped"
fi

perms=$(stat -c %a /etc/shadow)
if [ "$perms" = "640" ] || [ "$perms" = "600" ]; then
	echo  "[PASS] /etc/shadow permissions safe ($perms)"
	((score++))
else
	echo "[FAIL] /etc/shadow permissions unsafe ($perms)"
fi

root_users=$(awk -F: '$3 == 0 {print $1}' /etc/passwd)
if [ "$root_users" = "root" ]; then
	echo "[PASS] only root has UID 0"
	((score ++))
else
	echo "[FAIL] Extra UID 0 user found: ($root_users)"
fi

echo "--------------------------------"
echo "Final Score: $score / 5"

