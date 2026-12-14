# Home Lab

Sanitised configuration, scripts, detection rules and documentation from my personal enterprise lab. The lab is where I build and test the infrastructure and security work I do professionally: virtualisation, network segmentation, identity, monitoring, security operations, PKI and backup.

Full write ups with screenshots of the running system: **https://marvinsinclair.com/homelab/**

## Hardware

| Item | Detail |
|---|---|
| Server | Dell PowerEdge T420 tower, refurbished |
| Processors | 2 × Intel Xeon E5-2470 v2, 20 cores and 40 threads in total |
| Memory | 64 GB DDR3L ECC |
| Storage | 512 GB SATA SSD (hypervisor and most VM disks); 2 × 3 TB SAS in a ZFS mirror; 1 TB external USB drive for backups |
| Controller | Dell PERC H310 in non RAID mode |
| Network | 2 × 1 GbE onboard; one uplink, one reserved for a switch trunk |
| Hypervisor | Proxmox VE 9.2, UEFI boot |

The lab runs on a prepaid electricity supply, so it is switched off between sessions. Several designs in this repository (for example backups triggered at start up rather than by the clock) follow from that constraint.

## Network design

All network functions are virtual. One cable leaves the server. An OPNsense VM routes between five tagged VLANs on an internal, VLAN aware Linux bridge:

| VLAN | Zone | Contents | Policy summary |
|---|---|---|---|
| 10 | Servers | Domain controller, dashboard container | Monitoring and agent traffic only; blocked from other private networks |
| 20 | Clients | Windows 11 domain member | DNS and Active Directory ports to the domain controller only, agent traffic to the SIEM |
| 30 | DMZ | Reserved for public facing services | Default deny to private networks |
| 40 | Security | Wazuh SIEM | Receives agent traffic |
| 99 | Attack lab | Isolated | May ping its own gateway, nothing else |

## Projects

| # | Project | Discipline | Difficulty | Status | Folder |
|---|---|---|---|---|---|
| 01 | Virtualisation platform | Infrastructure | Intermediate | Completed | [01-proxmox](01-proxmox) |
| 02 | Segmented enterprise network | Network Security | Advanced | Completed | [02-opnsense](02-opnsense) |
| 03 | Mirrored ZFS storage | Storage and Resilience | Intermediate | Operational | [03-zfs](03-zfs) |
| 04 | Active Directory and Group Policy | Identity Management | Advanced | Completed | [04-active-directory](04-active-directory) |
| 05 | Monitoring dashboard | Monitoring and Operations | Foundation | Completed | [05-dashboard](05-dashboard) |
| 06 | SOC lab: Wazuh SIEM | Security Operations | Advanced | Experimental | [06-wazuh](06-wazuh) |
| 07 | Internal certificate authority | Identity and Trust | Advanced | Completed | [07-pki](07-pki) |
| 08 | Backup and recovery | Business Continuity | Intermediate | Completed | [08-backup](08-backup) |

Status meanings:

* **Completed:** built, tested against defined checks, and documented.
* **Operational:** built and in daily use; one or more items are still open or being verified.
* **Experimental:** implemented, but testing is still under way; no results are claimed yet.

## What is not in this repository

Nothing here is copied from the lab without review. See [docs/sanitisation-policy.md](docs/sanitisation-policy.md). In short: no passwords, keys, tokens, certificates, real addresses, hostnames, domain names or anything that identifies where the lab runs. Placeholders are written in angle brackets, for example `<DC_IP>`.

## Author

Marvin Sinclair Mkaliainga, IT Officer and cybersecurity specialist. [marvinsinclair.com](https://marvinsinclair.com) · [LinkedIn](https://linkedin.com/in/marvin-sinclair-mkaliainga-040577171)

This is a personal lab, listed separately from employment.
