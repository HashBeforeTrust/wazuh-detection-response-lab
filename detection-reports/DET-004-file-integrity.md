# DET-004 · Who removed application.conf?

**15 December 2026 · Ubuntu · Wazuh File Integrity Monitoring (FIM)**

The account `ubuntu` gained read and write access to `/opt/wazuh-lab/application.conf` after a change of ownership. Its first attempt to remove the file failed. The same account then ran `rm` as root through sudo. FIM recorded the deletion and a terminal check confirmed that the path was gone.

**Disposition — expected activity in a controlled lab.** All five file changes were detected. The failed removal is documented in the terminal only. No escalation was needed.

## Timeline

Times are local (UTC+01:00). Each alert row uses the Wazuh timestamp. The terminal clock was sampled before the failed command. The dashboard truncates the deletion timestamp, so it is shown to the second.

| Time | Rule / level | Observation | Evidence |
|---|---|---|---|
| 21:37:20.452 | 554 / 5 | Created by the lab operator with owner and group root, mode 0644. | [Baseline](../evidence/DET-004/02-baseline.webp) · [FIM](../evidence/DET-004/03-created.webp) |
| 21:47:50.371 | 550 / 7 | Login attempt limit changed from 5 to 3. Size remained 151 bytes. | [Terminal](../evidence/DET-004/04-edit.webp) |
| 21:51:30.738 | 550 / 7 | Mode changed from 0644 to 0600. Group and others lost read access. | [Permissions](../evidence/DET-004/05-permissions.webp) |
| 22:05:48.188 | 550 / 7 | Owner changed from root to ubuntu. Group remained root. | [Read test](../evidence/DET-004/06-ownership.webp) · [Alert](../evidence/DET-004/07-ownership-alert.webp) |
| 22:05:49.778 | 5402 / 3 | Sudo recorded ubuntu running chown as root. | [Command](../evidence/DET-004/09-sudo-chown.webp) · [Timeline](../evidence/DET-004/08-timeline.webp) |
| After 22:16:23 | Terminal | The owner tried rm without sudo and received Permission denied. | [Denied attempt](../evidence/DET-004/10-denied.webp) |
| 22:19:22 | 553 / 7 | FIM recorded the removal in real time. | [Deletion](../evidence/DET-004/13-deletion-alert.webp) · [Path check](../evidence/DET-004/11-removed.webp) |
| 22:19:24.171 | 5402 / 3 | Sudo recorded ubuntu running rm as root on the same path. | [Command](../evidence/DET-004/12-sudo-rm.webp) · [Timeline](../evidence/DET-004/14-deletion-timeline.webp) |

## Why the first removal failed

The directory belonged to root and had mode `0755`. The user `ubuntu` could list and traverse it but lacked write permission. Removing a directory entry required write and search permissions on that directory. Ownership of the file gave `ubuntu` read and write access under mode `0600`. It did not grant permission to remove the entry.

![The file owner receives Permission denied when attempting removal](../evidence/DET-004/10-denied.webp)

## What changed inside the file?

Three alerts shared the description “Integrity checksum changed.” Only the first involved a change to the file contents. The fields `syscheck.changed_attributes` and `syscheck.diff` distinguish the three operations.

```diff
-max_login_attempts=5
+max_login_attempts=3
```

| Operation | Reported attributes | SHA-256 |
|---|---|---|
| Edit line 10 | mtime, md5, sha1, sha256 | A → B |
| chmod 600 | permission | B → B |
| chown ubuntu | uid, user_name | B → B |

The local sha256sum readings matched the FIM values. Reconstructing both 151-byte versions from the displayed file and the recorded difference reproduced both hashes. The inode stayed at 1442200 through the last observed state before deletion.

```text
A  e13061371794eabfcbf14efd7c02e2270c9dc91defb55a65f4189ffb1a825aa0
B  33e1d2305a0a746625f5e1107d49d5c75ae4b30ecfe058b139aefab2873c3506
```

## Linking the changes to an account

The [agent configuration](../evidence/DET-004/01-configuration.webp) enabled real-time monitoring, attribute checks and change reporting for the lab directory. I matched the FIM records to journald by agent `001` (`ubuntu-victim`), exact path, operation and time. Both sudo records show source user `ubuntu`, target user `root` and terminal `/dev/pts/0`.

| Wazuh FIM event ID | Sudo event ID | Recorded command |
|---|---|---|
| 1797368748.65194 | 1797368749.66910 | `/usr/bin/chown ubuntu /opt/wazuh-lab/application.conf` |
| 1797369562.68436 | 1797369564.69965 | `/usr/bin/rm /opt/wazuh-lab/application.conf` |

Both FIM alerts appear before their corresponding sudo alerts in the dashboard. The timestamps reflect separate reporting streams. The sudo records identify the invoking account and command. They contain no exit status. FIM and the terminal checks establish the outcome.

![Deletion and privileged command alerts on the monitored agent](../evidence/DET-004/14-deletion-timeline.webp)

## Triage notes

The deletion rule carries ATT&CK labels T1070.004 and T1485. The sudo rule carries T1548.003. These labels alone cannot establish malicious intent or permanent data loss. The evidence identifies an account, with no independent verification of the person using it.

On a production system, I would check the change record and the service owner's approval, verify whether the service still had a working configuration, and preserve the sudo and FIM records. An unexplained transfer of a root-owned configuration to a regular account would warrant investigation even with an unchanged hash.
