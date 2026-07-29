# LinkedIn project description

I built a home detection engineering and incident response lab using Wazuh, Ubuntu, Kali Linux, and VirtualBox.

The environment uses a dedicated physical Ubuntu host for the Wazuh manager, indexer, and dashboard. A monitored Ubuntu VM and a Kali Linux VM communicate through an isolated internal network.

I validated File Integrity Monitoring and created a controlled incident scenario involving failed SSH authentication attempts, successful access with a valid account, privileged sudo activity, local-account creation, passwordless sudo configuration, and cron-based persistence.

The activity was investigated through Wazuh authentication alerts, journald events, sudo telemetry, and sensitive file changes. I mapped the findings to MITRE ATT&CK and documented the complete detection, investigation, containment, eradication, and verification process.
