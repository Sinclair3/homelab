# 01 Virtualisation platform

Proxmox VE on a Dell PowerEdge T420. Case study: https://marvinsinclair.com/homelab/proxmox/

## Bridges

| Bridge | Physical port | Purpose |
|---|---|---|
| `vmbr0` | `nic0` | Hypervisor management and the firewall WAN |
| `vmbr1` | none | Internal VLAN aware trunk; the firewall LAN and every lab VLAN |

`nic1` is reserved for a future trunk to a managed switch. See [interfaces.example](interfaces.example).

## Guests

| ID | Role | Platform | Notes |
|---|---|---|---|
| 100 | Firewall | OPNsense | WAN on `vmbr0`, LAN trunk on `vmbr1`; starts first |
| 101 | Test VM | Alpine Linux | VLAN tag changed to test each zone |
| 102 | Domain controller | Windows Server 2022 | q35, OVMF, TPM 2.0; disk on the ZFS mirror |
| 103 | Client | Windows 11 | Domain member |
| 104 | SIEM | Ubuntu 24.04, Wazuh 4.14 | Fixed memory, no ballooning |
| 105 | Dashboard | Debian 12 LXC, unprivileged | Homepage and Uptime Kuma in Docker |

## Memory health check (ECC, through EDAC)

The memory module was kept without a long memory test, so ECC error counters are checked instead:

```bash
dmesg | grep -i -E "edac|mce|memory error"
ls /sys/devices/system/edac/mc/
grep . /sys/devices/system/edac/mc/mc*/ce_count /sys/devices/system/edac/mc/mc*/ue_count
```

A corrected error count above 0 means watch the module; an uncorrected count above 0 means stop and replace it.
