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
| Wazuh agent | [001 · ubuntu-victim](../evidence/dashboard/03b-backdoor-account-created.png) |
| Monitored host | `ubuntu-VirtualBox` (SSH journal hostname) |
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

**29 July 2026 · UTC+02:00** — The SSH journal omits the year and UTC offset. Both come from the [endpoint clock](../evidence/endpoint/00-time.txt) and [file metadata](../evidence/endpoint/07-metadata.txt). Times are shown to the second.

| Local time | Observation | Evidence |
|---|---|---|
| 15:28:20–15:29:10 | Eight failed password attempts for `labuser` from `10.10.10.20` across three connections | [SSH journal](../evidence/endpoint/08-ssh-events.txt#L54-L73) |
| 15:30:34 | SSH accepted the password and opened a session on the third connection | [SSH journal](../evidence/endpoint/08-ssh-events.txt#L71-L75) |
| 15:33:10 | The sudoers file for `svc-backup` was created | [File birth time](../evidence/endpoint/07-metadata.txt#L1-L8) · [Permissions granted](../evidence/endpoint/04-sudoers.txt) |
| 15:35:47 | The heartbeat script was created | [File birth time](../evidence/endpoint/07-metadata.txt#L17-L24) · [Script](../evidence/endpoint/06-script.txt) |
| 15:36:34 | The cron file was created | [File birth time](../evidence/endpoint/07-metadata.txt#L9-L16) |
| 15:37:18 | The cron file was last modified. The collected entry schedules the script every minute as root. | [Modification time](../evidence/endpoint/07-metadata.txt#L9-L16) · [Cron entry](../evidence/endpoint/05-cron.txt) |

### Analyst assessment

The last failure and the successful login were 84 seconds apart. Both share SSH process ID `3589` and client port `56510`. The count includes only `Failed password` records to avoid counting the corresponding PAM messages twice.

Mistyped passwords could explain the login sequence alone. The passwordless sudo grant and scheduled root task warrant escalation. In this controlled exercise, both changes match the [planned scenario](../scenarios/01-ssh-account-persistence.md). In production, verify the change request and correlate privileged commands with the SSH session before attributing the writes to a user.

**Dashboard correlation.** The [account creation record](../evidence/dashboard/03b-backdoor-account-created.png) shows 13:31:24 in the raw log. The [sudoers write](../evidence/dashboard/04-sudoers-file-written.png) follows at 13:33:10. Its matching file birth time is 15:33:10 +0200. The raw timestamps omit the UTC offset. See the [SSH](../detection-reports/DET-001-ssh.md), [account](../detection-reports/DET-002-account.md) and [cron](../detection-reports/DET-003-cron.md) reports for source-specific timelines.

**Evidence limits.** The [account record](../evidence/endpoint/02-account.txt) confirms that the account existed when evidence was collected. File timestamps establish when artifacts appeared. They cannot establish the exact time of account creation, first sudo use, first successful script execution or cleanup.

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
