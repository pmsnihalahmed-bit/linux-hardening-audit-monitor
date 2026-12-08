# Linux Hardening & Monitoring Lab

This is a Linux system administration project I built on an Ubuntu 24.04 Server VM to practice securing a server and automating basic health and security checks using Bash and `systemd`.

## What I Configured

* **SSH Hardening (`configs/99-hardening.conf`):** Used a drop-in config file to disable root login (`PermitRootLogin no`), limit login attempts to 3 (`MaxAuthTries 3`), and turn off X11 forwarding.
* **Firewall (`ufw`):** Blocked all incoming traffic by default and only allowed ports `22/tcp` (SSH) and `80/tcp` (HTTP).
* **Restricted Sudo User (`configs/ops-auditor`):** Created an `ops-auditor` user that can only run `systemctl status` and `journalctl` without a password. Added `NOEXEC:` so the user cannot escape into a root shell from the `less` pager.
* **Fail2ban (`configs/jail.local`):** Set up `fail2ban` for `sshd` using `backend = systemd` to watch `journald` and ban IPs after 3 failed login attempts.

## Scripts & Automation

* **`scripts/security_audit.sh`:** Runs 5 quick checks (SSH root login, UFW status, `fail2ban` status, `/etc/shadow` permissions, and making sure only `root` has UID `0`) and prints a final score.
* **`scripts/system_monitor.sh`:** Checks root disk usage (`>= 80%`), RAM usage (`>= 85%`), whether `ssh`, `ufw`, and `fail2ban` are running, and failed SSH logins in the last 10 minutes. Logs alerts to `journald` using `logger`.
* **`systemd/sys-monitor.service` & `.timer`:** Runs `system_monitor.sh` automatically 1 minute after boot and then every 5 minutes.

## Sample Audit Output

```text
--- Linux Security Audit ---
[PASS] SSH root login disabled
[PASS] UFW firewall active
[PASS] Fail2ban running
[PASS] /etc/shadow permissions safe (640)
[PASS] only root has UID 0
------------------------------
Final Score: 5 / 5
```

*(Sample monitor alerts and audit logs are saved in the `reports/` folder.)*

## How to Run

```bash
# Run the security audit script
sudo ./scripts/security_audit.sh

# Check if the monitor timer is scheduled
systemctl list-timers --all | grep sys-monitor

# View system monitor logs
sudo journalctl -t sys-monitor -n 10 --no-pager
```
