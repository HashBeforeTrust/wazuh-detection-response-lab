# Configuration notes

## File Integrity Monitoring

The file [`fim-fragment.xml`](fim-fragment.xml) contains the monitoring paths used in the lab.

After changing the endpoint configuration:

```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent --no-pager
```

The repository intentionally excludes complete Wazuh configuration files, enrollment keys, certificates, and installation archives.
