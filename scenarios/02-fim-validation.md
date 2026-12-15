# File integrity monitoring on Ubuntu

**Completed on 15 December 2026.** [DET-004](../detection-reports/DET-004-file-integrity.md) documents the run with a disposable application.conf file, including permission and ownership changes. The shorter procedure below uses a unique temporary file for repeat tests.

## Repeat test

1. On the monitored Ubuntu VM, check that the agent is connected and that the [FIM configuration](../configuration/fim-fragment.xml) covers the existing directory `/opt/wazuh-lab`. Confirm that the baseline scan has finished. Use only a disposable lab directory.
2. In the same terminal, create a unique sample. Keep the printed path for the dashboard filter.

```bash
sample=$(sudo mktemp /opt/wazuh-lab/fim-review-XXXXXXXX) && printf '%s\n' "$sample"
```

3. Wait for the creation alert. Record its ID and original timestamp. If creation failed or no alert arrives, stop and check the path, agent and monitoring settings.
4. Append harmless text to that sample and record its SHA-256 digest.

```bash
printf 'approved lab change\n' | sudo tee -a "${sample:?}" >/dev/null
sudo sha256sum -- "$sample"
```

5. Wait for the modification alert and compare its new digest with the local value. After preserving the evidence, remove only the sample created above.

```bash
case "${sample:?}" in
  /opt/wazuh-lab/fim-review-????????) sudo rm -- "$sample" ;;
esac
```

6. Look for the deletion event. Filter by agent and exact `syscheck.path`. Export sanitized alert JSON for each stage. Record rule ID, level, event type, timestamp with time zone, path and available hashes. Mark missing events explicitly.

**Review criteria.** All three changes should reference the same path. Compare the modification hash when available. A controlled file change is an expected detection. Decide whether the same change would warrant escalation on a production host and explain why.

[Wazuh FIM exercise](https://documentation.wazuh.com/current/proof-of-concept-guide/poc-file-integrity-monitoring.html)
