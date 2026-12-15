# DET-001 · SSH failures followed by a successful login

**Decision — escalate for session review.** On 29 July 2026, the Ubuntu SSH journal recorded eight password failures in 50 seconds. The final connection then authenticated as `labuser`. A successful login after repeated failures merits review even when the password was entered manually during an exercise.

[Incident IR-001](../incident-reports/IR-001-ssh-account-persistence.md) · [Wazuh failure alerts](../evidence/dashboard/01-ssh-auth-failed.png) · [Endpoint clock](../evidence/endpoint/00-time.txt)

## What triggered the review?

The Wazuh dashboard shows rule **5763** at level **10** for agent `ubuntu-victim`, alongside authentication failures under rule **5760**. Its 23 search hits include PAM and summary messages. Counting every hit as one password attempt would inflate the result.

The table uses the [SSH journal](../evidence/endpoint/08-ssh-events.txt#L53-L75) and the endpoint clock (UTC+02:00). Each row groups the same source IP, user, client port and SSH process. Only explicit `Failed password` records count toward the total.

| Local time | Source port | SSH PID | Failures | Outcome |
|---|---:|---:|---:|---|
| 15:28:20–15:28:30 | 60688 | 3555 | 3 | No success in this connection |
| 15:28:44–15:28:53 | 49558 | 3560 | 3 | No success in this connection |
| 15:29:00–15:30:34 | 56510 | 3589 | 2 | Password accepted and session opened |

The last failure and success share PID 3589 and source port 56510. The gap was **84 seconds**. The earlier [invalid username](../evidence/endpoint/08-ssh-events.txt#L29-L38) belongs to a different account and time window.

## What changes the decision?

A user correcting a mistyped password could produce a similar sequence. The later [creation of a privileged account](DET-002-account.md) makes routine login trouble a weaker explanation. Confirm the session owner and any approved change before declaring unauthorized access. The exercise used valid credentials deliberately. The logs do not establish that a password was guessed.

**Correlation limit.** The dashboard shows 15:37:55 for rule 5763. Its visible columns omit the source IP and user. The [PAM session screenshot](../evidence/dashboard/02-ssh-auth-success.png) alone cannot identify the SSH client either. The journal establishes the sequence. Linking that particular Wazuh alert to it requires the original alert JSON and event timestamps.

## Repeat the review in Wazuh

Filter the exercise date by `agent.id` equal to `001` and inspect rules `5760` and `5763`. Open the full records, compare source, account and original log time, then inspect successful SSH records for the same pair. Preserve the alert IDs and raw event times. In a live case, escalate unexpected access and scope activity across other hosts.

**ATT&CK context** · T1110 (simulated repeated attempts) · T1078 (valid account use).
