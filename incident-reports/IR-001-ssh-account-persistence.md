# IR-001 — SSH Account Compromise and Cron Persistence

## Executive summary

Wazuh detected repeated SSH authentication failures against an Ubuntu endpoint, followed by a successful login from the same laboratory source host. After authentication, the user performed privileged operations, created a local account, granted it passwordless sudo access, and established cron-based persistence.

The activity was generated intentionally inside an isolated laboratory environment. No production or third-party systems were involved.

## Incident classification

| Field | Value |
|---|---|
| Incident ID | `IR-001` |
| Severity | High |
| Status | Contained and eradicated |
| Detection platform | Wazuh |
| Monitored host | `ubuntu-victim` |
| Source IP | `10.10.10.20` |
| Destination IP | `10.10.10.10` |
| Destination port | `22/TCP` |
| Initial account | `labuser` |
| Created account | `svc-backup` |

## Environment

| Component | Address | Purpose |
|---|---:|---|
| Kali Linux VM | `10.10.10.20` | Controlled attack simulation |
| Ubuntu endpoint VM | `10.10.10.10` | Monitored target |
| Ubuntu NAT interface | `10.0.2.15` | Agent connectivity |
| Wazuh server | `192.168.1.16` | Manager, indexer, dashboard |

## Initial detection

The incident began with repeated failed SSH authentication attempts. A successful SSH session from the same source followed. Subsequent Wazuh alerts showed privileged sudo activity and file-system changes associated with local account persistence.

One confirmed event used Wazuh rule `5402`:

```text
Successful sudo to ROOT executed.
```

The recorded command was:

```text
/usr/bin/chmod 644 /etc/cron.d/lab-heartbeat
```

## Timeline

Replace the placeholders below with the exact timestamps from the dashboard and endpoint evidence before publishing.

| Time | Event | Evidence |
|---|---|---|
| `TBD` | First failed SSH authentication | Wazuh / SSH journal |
| `TBD` | Additional failed authentication attempts | Wazuh / SSH journal |
| `TBD` | Successful login as `labuser` | Wazuh authentication event |
| `TBD` | Privileged sudo activity began | Wazuh rule `5402` |
| `TBD` | Local account `svc-backup` created | FIM and endpoint evidence |
| `TBD` | Passwordless sudoers entry created | FIM and endpoint evidence |
| `TBD` | Persistence script created | FIM and endpoint evidence |
| `TBD` | Cron job created | FIM and endpoint evidence |
| `TBD` | Heartbeat script executed as root | `/var/log/lab-heartbeat.log` |
| `TBD` | Persistence artifacts removed | FIM deletion events |

## Indicators of compromise

### Network

- Source IP: `10.10.10.20`
- Destination IP: `10.10.10.10`
- Service: SSH
- Destination port: `22/TCP`

### Accounts

- Target account: `labuser`
- Suspicious account: `svc-backup`

### Files

- `/etc/sudoers.d/svc-backup`
- `/etc/cron.d/lab-heartbeat`
- `/usr/local/bin/lab-heartbeat`
- `/var/log/lab-heartbeat.log`

### Sensitive files modified

- `/etc/passwd`
- `/etc/group`

## Technical analysis

The source host generated multiple authentication failures against the Ubuntu endpoint. A valid login followed shortly afterwards. During the authenticated session, `labuser` executed privileged commands through sudo.

A new local account named `svc-backup` was created. A sudoers entry granted the account unrestricted passwordless root privileges. The user then created `/usr/local/bin/lab-heartbeat` and scheduled it through `/etc/cron.d/lab-heartbeat` to execute every minute as root.

The script itself was harmless and only appended timestamps to `/var/log/lab-heartbeat.log`; however, the technique accurately simulated a common persistence pattern.

Wazuh provided visibility through:

- SSH authentication events,
- sudo command execution events,
- File Integrity Monitoring alerts,
- sensitive file changes,
- account-related file modifications.

## MITRE ATT&CK mapping

| Technique | ID | Observed activity |
|---|---|---|
| Brute Force | `T1110` | Repeated SSH password failures |
| Valid Accounts | `T1078` | Successful use of `labuser` |
| Remote Services: SSH | `T1021.004` | Remote access over SSH |
| Create Account: Local Account | `T1136.001` | Creation of `svc-backup` |
| Account Manipulation | `T1098` | Passwordless sudo configuration |
| Sudo and Sudo Caching | `T1548.003` | Root commands through sudo |
| Scheduled Task/Job: Cron | `T1053.003` | Cron-based persistence |

## Severity assessment

The incident was classified as **High** because the activity resulted in:

- successful remote access,
- privileged command execution,
- creation of a persistent local account,
- unrestricted passwordless sudo access,
- recurring execution as root.

## Containment

- Stopped further laboratory activity from the Kali source host.
- Reviewed active SSH sessions.
- Confirmed the persistence paths and account details.

## Eradication

The following artifacts were removed:

```bash
sudo rm -f /etc/cron.d/lab-heartbeat
sudo rm -f /usr/local/bin/lab-heartbeat
sudo rm -f /etc/sudoers.d/svc-backup
sudo userdel -r svc-backup
sudo rm -f /var/log/lab-heartbeat.log
```

## Verification

```bash
getent passwd svc-backup
sudo test ! -e /etc/sudoers.d/svc-backup && echo "sudoers removed"
sudo test ! -e /etc/cron.d/lab-heartbeat && echo "cron removed"
sudo test ! -e /usr/local/bin/lab-heartbeat && echo "script removed"
```

Wazuh was then used to verify deletion events and confirm that the endpoint returned to the expected state.

## Recommendations

1. Disable SSH password authentication.
2. Enforce public-key authentication.
3. Set `PermitRootLogin no`.
4. Reduce `MaxAuthTries`.
5. Restrict SSH access by source network.
6. Alert on new entries under `/etc/sudoers.d`.
7. Alert on changes under `/etc/cron.d` and privileged executable directories.
8. Correlate failed authentication attempts with later successful access from the same source.
9. Review unexpected local accounts and passwordless sudo permissions.
10. Consider automated temporary blocking through Wazuh Active Response.

## Conclusion

The lab demonstrated an end-to-end detection and response workflow covering initial access, privilege abuse, account persistence, cron persistence, investigation, containment, eradication, and verification.
