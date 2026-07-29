# Evidence index

## Included dashboard evidence

- `01-threat-hunting-report-overview.png` — general Wazuh report and alert distribution.
- `02-sudo-events-list.png` — multiple successful sudo-to-root events.
- `03-sudo-command-detail-cron-permissions.png` — event details showing `labuser` executing `chmod 644 /etc/cron.d/lab-heartbeat` as root.
- `04-cron-persistence-terminal.png` — endpoint terminal evidence for the heartbeat script and cron entry.
- `05-isolated-network-validation.png` — successful communication between Kali and Ubuntu in the isolated network.

## Recommended additional evidence

Add sanitized screenshots or exported JSON for:

- failed SSH authentication,
- successful SSH authentication,
- `/etc/passwd` modification,
- `/etc/group` modification,
- `/etc/sudoers.d/svc-backup` creation,
- `/usr/local/bin/lab-heartbeat` creation,
- `/etc/cron.d/lab-heartbeat` creation,
- removal of the persistence artifacts.

## Evidence handling rules

Do not publish:

- passwords,
- Wazuh agent enrollment keys,
- certificates or private keys,
- API credentials,
- installation password archives,
- unrelated personal data,
- full private logs when a sanitized excerpt is sufficient.
