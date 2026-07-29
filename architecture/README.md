# Lab architecture

```mermaid
flowchart TB
    subgraph Physical[Physical devices]
      W[Ubuntu laptop\nWazuh all-in-one\n192.168.1.16]
      H[Windows host\nVirtualBox]
    end

    subgraph VMs[Virtual machines on Windows]
      K[Kali Linux\n10.10.10.20]
      U[Ubuntu endpoint\n10.10.10.10 internal\n10.0.2.15 NAT]
    end

    K <-->|VirtualBox Internal Network\n10.10.10.0/24| U
    U -->|Agent telemetry| W
    H --- K
    H --- U
```

## Network design

- `10.10.10.0/24` is the isolated attack-simulation network.
- Kali targets only `10.10.10.10`.
- The Ubuntu endpoint communicates with Wazuh through its NAT interface.
- The physical Wazuh server is not used as an attack target.
