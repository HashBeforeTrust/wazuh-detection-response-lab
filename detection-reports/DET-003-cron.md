# DET-003 · Root cron job linked to a newly created script

**Decision — investigate scheduled execution as root.** The collected cron file schedules a script every minute. During this exercise the script only appended a timestamp to a lab log. The key question is whether the task, command and execution account match an approved change.

[Incident IR-001](../incident-reports/IR-001-ssh-account-persistence.md) · [Account investigation](DET-002-account.md)

## Timeline and confidence

| Clock | Evidence | Interpretation |
|---|---|---|
| 15:35:47 +0200 | [Script metadata](../evidence/endpoint/07-metadata.txt#L17-L24) | The root-owned executable appeared 47 seconds before the cron file. |
| 13:36:34 raw | [Wazuh sudo event](../evidence/dashboard/05a-cron-file-created.png) | `labuser` ran a privileged write targeting the cron path. |
| 15:36:34 +0200 | [Cron file metadata](../evidence/endpoint/07-metadata.txt#L9-L16) | File creation time agrees with the two-hour difference seen in DET-002. |
| 13:36:48 raw | [Wazuh rule 5402](../evidence/dashboard/05b-cron-file-permissions.png) | A permission change followed the write by 14 seconds. |
| 15:37:18 +0200 | [Last modification](../evidence/endpoint/07-metadata.txt#L9-L16) | The file changed after creation. Its original content is unavailable. |

The [cron entry](../evidence/endpoint/05-cron.txt) references the exact path of the [captured script](../evidence/endpoint/06-script.txt). Rule 5402 establishes a successful sudo operation. The schedule and script establish what was configured. Confirming the first execution requires a matching cron runtime record or timestamped output.

## Analyst assessment

Maintenance and monitoring jobs can legitimately run as root. Check the asset owner, expected schedule and script provenance. Escalate an unapproved task when the target script is new or changed outside the maintenance window. Preserve both files and their metadata before remediation.

## Repeat the review in Wazuh

Filter agent `001` for the `sudo` decoder and search `data.command` for `lab-heartbeat`. Look for file integrity events on both paths using `syscheck.path`. Compare any hashes with a trusted baseline. Capture cron runtime logs separately and document any gaps. The linked dashboard records here are sudo events.

**ATT&CK context** · T1053.003 (cron).
