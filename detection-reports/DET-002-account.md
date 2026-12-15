# DET-002 · New local account followed by a passwordless sudo grant

**Decision — high priority in a live environment.** Wazuh recorded `labuser` running an account creation command as root. The resulting account, `svc-backup`, received an unrestricted passwordless sudo entry. The exercise authorized both changes.

[Incident IR-001](../incident-reports/IR-001-ssh-account-persistence.md) · [Previous detection](DET-001-ssh.md)

## Reconstructing the change

The dashboard identifies agent `001` as `ubuntu-victim`. The same document carries `ubuntu-VirtualBox` as the original hostname. This resolves the apparent difference between the dashboard and the journal.

| Raw log time, 29 July | Evidence | Finding |
|---|---|---|
| 13:31:24 | [Sudo alert, rule 5403](../evidence/dashboard/03a-useradd-command-executed.png) | Source user `labuser`, target `root`, terminal `/dev/pts/1`. The command requested the account `svc-backup`. |
| 13:31:24 | [Account creation event](../evidence/dashboard/03b-backdoor-account-created.png) | The useradd decoder recorded UID and GID 1002, home directory and shell. |
| 13:33:10 | [Sudoers write](../evidence/dashboard/04-sudoers-file-written.png) | The same source user ran a privileged write to the account-specific sudoers file. |

**Elapsed time — 1 minute 46 seconds.** The [account record](../evidence/endpoint/02-account.txt) confirms the UID and shell. The [collected policy](../evidence/endpoint/04-sudoers.txt) shows the scope of the grant. The [file creation metadata](../evidence/endpoint/07-metadata.txt#L1-L8) shows 15:33:10 +0200, exactly two hours ahead of the raw sudo event. The raw log omits its offset, so this report keeps the two clocks separate.

## Analyst assessment

Rule 5403 flags first observed sudo use. The account creation event confirms the command's outcome. The sudoers file is the critical additional evidence because it reveals what the account was allowed to do. The evidence does not establish that anyone subsequently used that grant.

A backup agent deployment could explain the account name. Check the change record, service owner and expected privileges. An interactive shell and unrestricted sudo deserve review even for an approved service. If unauthorized, preserve the policy and account details, then escalate for containment and review of other changes by the same actor.

## Repeat the review in Wazuh

Filter agent `001` for `decoder.name` equal to `sudo` or `useradd`. Search `full_log` for `svc-backup`. Compare the target account, initiating user and timestamps with the file evidence. Keep the two event types distinct when counting detections.

**ATT&CK context** · T1136.001 (local account creation) · T1548.003 (sudo).
