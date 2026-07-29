# GitHub setup

## Recommended repository name

```text
wazuh-detection-response-lab
```

## Repository description

```text
Home SOC lab built with Wazuh to detect and investigate SSH abuse, privileged Linux activity, account persistence, cron persistence, and file integrity changes.
```

## Recommended topics

```text
wazuh
soc
siem
incident-response
detection-engineering
linux-security
mitre-attack
blue-team
cybersecurity-lab
kali-linux
```

## Create and push from Windows PowerShell

```powershell
cd C:\path\to\wazuh-detection-response-lab
git init
git add .
git commit -m "Initial Wazuh detection and incident response lab"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/wazuh-detection-response-lab.git
git push -u origin main
```

Before pushing, replace all `TBD` timeline values and review the evidence for secrets.
