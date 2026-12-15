# Wazuh Detection Engineering & Incident Response Lab

> A home SOC laboratory built to generate, detect, investigate, and document Linux security events with Wazuh.

![Wazuh](https://img.shields.io/badge/Wazuh-SIEM%2FXDR-005571)
![Linux](https://img.shields.io/badge/Linux-Ubuntu-E95420)
![Kali](https://img.shields.io/badge/Kali-Attack%20Simulation-557C94)
![MITRE ATT&CK](https://img.shields.io/badge/MITRE-ATT%26CK-red)
![Status](https://img.shields.io/badge/Status-Active%20Lab-success)

## Detection reports

DET-001 through DET-003 cover one controlled [SSH incident](incident-reports/IR-001-ssh-account-persistence.md) on 29 July 2026. Each report links dashboard evidence to endpoint records and states what remains uncertain.

| Report | Analyst question | Finding |
|---|---|---|
| [DET-001 · SSH](detection-reports/DET-001-ssh.md) | Was access obtained after repeated failures? | Eight failures, then an accepted password 84 seconds after the last failure. |
| [DET-002 · Local account](detection-reports/DET-002-account.md) | What privileges did the new account receive? | A passwordless sudo policy followed account creation by 106 seconds. |
| [DET-003 · Cron](detection-reports/DET-003-cron.md) | What was scheduled to run as root? | A newly created script was scheduled every minute. |
| [DET-004 · File integrity](detection-reports/DET-004-file-integrity.md) | Why could the owner edit a file but fail to delete it? | FIM captured five changes. Sudo logs identified the account behind the ownership change and deletion. |

The [Ubuntu FIM exercise](scenarios/02-fim-validation.md) ran separately on 15 December 2026.

## Project overview

This project documents a small detection engineering and incident response environment built with a dedicated Wazuh server, a monitored Ubuntu endpoint, and an isolated Kali Linux attack-simulation host.

The lab was designed to demonstrate the complete defensive workflow:

1. Build an isolated test environment.
2. Generate controlled security activity.
3. Collect endpoint telemetry with the Wazuh agent.
4. Detect events in the Wazuh dashboard.
5. Correlate multiple alerts into a single incident.
6. Map activity to MITRE ATT&CK.
7. Contain and remove the simulated persistence mechanisms.
8. Produce a structured incident report.

## Architecture

```mermaid
flowchart LR
    K[Kali Linux VM\n10.10.10.20\nAttack simulation]
    U[Ubuntu VM\n10.10.10.10 internal\n10.0.2.15 NAT\nWazuh agent]
    W[Physical Ubuntu laptop\n192.168.1.16\nWazuh Manager + Indexer + Dashboard]

    K -->|SSH activity\nIsolated VirtualBox network| U
    U -->|Wazuh telemetry\nTCP 1514/1515| W
```

The Kali and Ubuntu virtual machines communicate through an isolated VirtualBox Internal Network. The Ubuntu endpoint also uses a NAT interface to reach the physical Wazuh server.

## Environment

| Component | Address | Role |
|---|---:|---|
| Wazuh server | `192.168.1.16` | Manager, indexer, dashboard |
| Ubuntu endpoint | `10.10.10.10` | Monitored Linux host |
| Ubuntu NAT interface | `10.0.2.15` | Agent communication and updates |
| Kali Linux | `10.10.10.20` | Controlled attack simulation |
| Internal network | `10.10.10.0/24` | Isolated laboratory segment |

## Validated detection scenarios


### 1. SSH abuse followed by persistence

The lab simulated the following sequence.

- repeated failed SSH authentication attempts,
- successful access with a valid laboratory account,
- privileged command execution through `sudo`,
- creation of a local account named `svc-backup`,
- creation of a passwordless sudoers entry,
- creation of a harmless persistence script,
- cron-based execution of the script as root.

See: [`scenarios/01-ssh-account-persistence.md`](scenarios/01-ssh-account-persistence.md)

## Key findings

- Wazuh successfully collected SSH and sudo events from `journald`.
- File Integrity Monitoring provided visibility into sensitive file changes.
- Wazuh rule `5402` identified successful sudo execution to root.
- The same incident could be reconstructed from authentication events, privileged command logs, and FIM alerts.
- The endpoint reported its NAT address (`10.0.2.15`) to Wazuh while the attack occurred against its isolated address (`10.10.10.10`).

## MITRE ATT&CK mapping

| Technique | ID | Evidence generated in the lab |
|---|---|---|
| Brute Force | `T1110` | Repeated failed SSH authentication |
| Valid Accounts | `T1078` | Successful access using `labuser` |
| Remote Services: SSH | `T1021.004` | Remote SSH session from Kali |
| Create Account: Local Account | `T1136.001` | Creation of `svc-backup` |
| Account Manipulation | `T1098` | Passwordless sudoers entry |
| Sudo and Sudo Caching | `T1548.003` | Commands executed as root through sudo |
| Scheduled Task/Job: Cron | `T1053.003` | `/etc/cron.d/lab-heartbeat` |

## Incident report and evidence

[Read IR-001 — SSH Account Compromise and Cron Persistence](incident-reports/IR-001-ssh-account-persistence.md)

Eight failed password attempts preceded a successful SSH login. Six minutes after login, a cron file appeared on the endpoint. The report explains how the events were correlated and which timestamps remain unverified.

- [SSH authentication records](evidence/endpoint/08-ssh-events.txt)
- [File timestamps and ownership](evidence/endpoint/07-metadata.txt)
- [Local account](evidence/endpoint/02-account.txt) and [sudo permissions](evidence/endpoint/04-sudoers.txt)
- [Cron schedule](evidence/endpoint/05-cron.txt) and [heartbeat script](evidence/endpoint/06-script.txt)
- [Wazuh dashboard screenshots](evidence/dashboard/)

## Reproducing the lab

1. Deploy Wazuh all-in-one on a dedicated Ubuntu host.
2. Create Ubuntu and Kali Linux virtual machines.
3. Connect both VMs to the same VirtualBox Internal Network.
4. Assign `10.10.10.10/24` to Ubuntu and `10.10.10.20/24` to Kali.
5. Install the Wazuh agent on Ubuntu.
6. Add the FIM fragment from [`configuration/fim-fragment.xml`](configuration/fim-fragment.xml) to the existing `<syscheck>` section.
7. Execute the scenarios only inside the isolated laboratory network.
8. Record the endpoint time zone and correlate SSH events with file timestamps from your own run.

## Defensive recommendations

- Disable SSH password authentication where possible.
- Use public-key authentication.
- Disable direct root login over SSH.
- Restrict SSH exposure with firewall rules.
- Monitor `/etc/passwd`, `/etc/group`, `/etc/sudoers.d`, `/etc/cron.d`, and privileged executable directories.
- Correlate failed authentication attempts with a later successful login from the same source.
- Review unexpected local accounts and passwordless sudo entries.

## Future improvements

- Add a custom Wazuh correlation rule for failed-to-successful SSH authentication.
- Configure Wazuh Active Response for temporary source-IP blocking.
- Add Windows telemetry with Sysmon.
- Add an intentionally vulnerable web application for web-attack detection.
- Export sanitized alert JSON and build a detection coverage matrix.

## Ethics and scope

All activity was performed against systems owned by the project author inside an isolated laboratory environment. The commands and scenarios are intended for defensive education and authorized testing only.

## Author

**HashBeforeTrust**  
Detection engineering, SOC analysis, and incident response portfolio project.
