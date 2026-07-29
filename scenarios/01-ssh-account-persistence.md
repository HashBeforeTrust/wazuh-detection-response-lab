# Scenario 02 — SSH account compromise and cron persistence

## Objective

Simulate a controlled Linux intrusion sequence and investigate it through Wazuh authentication, sudo, and File Integrity Monitoring telemetry.

## Attack flow

1. Generate repeated failed SSH authentication attempts from Kali.
2. Log in with the valid laboratory account `labuser`.
3. Execute privileged commands through `sudo`.
4. Create the local account `svc-backup`.
5. Grant the account passwordless sudo access.
6. Create a harmless heartbeat script.
7. Schedule the script through cron.
8. Investigate and remove the persistence artifacts.

## Systems

| System | Address | Role |
|---|---:|---|
| Kali Linux | `10.10.10.20` | Simulated attacker |
| Ubuntu endpoint | `10.10.10.10` | Monitored target |
| Wazuh server | `192.168.1.16` | Detection and investigation |

## Controlled test commands

### Authentication activity

```bash
ssh labuser@10.10.10.10
```

Several incorrect passwords were entered before one valid login.

### Laboratory persistence artifacts

```bash
sudo useradd -m -s /bin/bash svc-backup
echo 'svc-backup:LabPass123!' | sudo chpasswd

echo 'svc-backup ALL=(ALL) NOPASSWD:ALL' \
  | sudo tee /etc/sudoers.d/svc-backup
sudo chmod 440 /etc/sudoers.d/svc-backup

cat <<'SCRIPT' | sudo tee /usr/local/bin/lab-heartbeat
#!/bin/bash
echo "$(date -Is) persistence-test" >> /var/log/lab-heartbeat.log
SCRIPT
sudo chmod 755 /usr/local/bin/lab-heartbeat

echo '* * * * * root /usr/local/bin/lab-heartbeat' \
  | sudo tee /etc/cron.d/lab-heartbeat
sudo chmod 644 /etc/cron.d/lab-heartbeat
```

The script is intentionally harmless and only writes a timestamp to a local log file.

## Expected detections

- Failed SSH authentication attempts.
- Successful SSH authentication from the same source.
- Successful sudo execution to root.
- Modification of `/etc/passwd` and `/etc/group`.
- Creation of `/etc/sudoers.d/svc-backup`.
- Creation of `/usr/local/bin/lab-heartbeat`.
- Creation of `/etc/cron.d/lab-heartbeat`.

## Confirmed Wazuh evidence

Wazuh rule `5402` recorded successful sudo execution to root. One observed command was:

```text
/usr/bin/chmod 644 /etc/cron.d/lab-heartbeat
```

The event identified:

- source user: `labuser`
- destination user: `root`
- working directory: `/home/labuser`
- log source: `journald`

## MITRE ATT&CK mapping

| Technique | ID |
|---|---|
| Brute Force | `T1110` |
| Valid Accounts | `T1078` |
| Remote Services: SSH | `T1021.004` |
| Create Account: Local Account | `T1136.001` |
| Account Manipulation | `T1098` |
| Sudo and Sudo Caching | `T1548.003` |
| Scheduled Task/Job: Cron | `T1053.003` |

## Safety note

Run this scenario only in an isolated lab. Remove all generated accounts, sudoers entries, scripts, and cron jobs after collecting evidence.
