# Scenario 01 — File Integrity Monitoring

## Objective

Validate that Wazuh detects file creation, modification, and deletion on the monitored Ubuntu endpoint.

## Monitored directory

```text
/opt/wazuh-lab
```

## Test activity

```bash
sudo mkdir -p /opt/wazuh-lab
echo "secret document" | sudo tee /opt/wazuh-lab/secret.txt
echo "modified content" | sudo tee -a /opt/wazuh-lab/secret.txt
sudo rm /opt/wazuh-lab/secret.txt
```

## Expected detections

- File added to the monitored directory.
- File content or integrity checksum changed.
- File deleted from the monitored directory.

## Data source

Wazuh File Integrity Monitoring (`syscheck`).

## Investigation fields

- `agent.name`
- `syscheck.path`
- `syscheck.event`
- `rule.id`
- `rule.description`
- `rule.level`
- `timestamp`

## Result

Wazuh successfully displayed the creation, modification, and deletion of `secret.txt` in the dashboard.
