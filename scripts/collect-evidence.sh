#!/usr/bin/env bash
set -euo pipefail

OUT="${HOME}/wazuh-evidence-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

echo "[+] Collecting evidence into: $OUT"

date -Is > "$OUT/00-timestamp.txt"
hostnamectl > "$OUT/01-host-info.txt"
ip -4 -br a > "$OUT/02-network.txt"
systemctl status wazuh-agent --no-pager > "$OUT/03-wazuh-agent-status.txt" || true
sudo journalctl -u ssh --since "24 hours ago" --no-pager > "$OUT/04-ssh-events.txt" || true
getent passwd svc-backup > "$OUT/05-svc-backup-passwd.txt" || true
id svc-backup > "$OUT/06-svc-backup-id.txt" 2>&1 || true

for file in \
  /etc/sudoers.d/svc-backup \
  /etc/cron.d/lab-heartbeat \
  /usr/local/bin/lab-heartbeat \
  /var/log/lab-heartbeat.log; do
  safe_name="$(echo "$file" | sed 's#^/##; s#/#_#g')"
  if sudo test -e "$file"; then
    sudo stat "$file" > "$OUT/${safe_name}.stat.txt"
    sudo cat "$file" > "$OUT/${safe_name}.content.txt"
  fi
done

echo "[+] Evidence collection completed."
echo "[!] Review and sanitize the files before publishing."
