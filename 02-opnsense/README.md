# 02 Segmented enterprise network

OPNsense VM routing five VLANs with a default deny policy between zones. Case study: https://marvinsinclair.com/homelab/opnsense/

## VLAN devices

All VLANs are 802.1Q children of the LAN trunk interface. Each has a static gateway address, its own DHCP scope and the same outbound NAT rule (source: the lab supernet).

| Tag | Interface | Zone |
|---|---|---|
| 10 | SERVERS | Servers |
| 20 | ClientsVLAN | Clients |
| 30 | DMZVLAN | DMZ |
| 40 | SecurityVLAN | Security tooling |
| 99 | ATTACKLAB | Isolated attack lab |

## Aliases

| Alias | Type | Content |
|---|---|---|
| `PRIVATE_NETS` | Network(s) | All RFC 1918 ranges |
| `DC_SERVERS` | Host(s) | `<DC_IP>` |
| `AD_TCP` | Port(s) | 53, 88, 135, 389, 445, 464, 636, 3268, 3269, 49152:65535 |
| `AD_UDP` | Port(s) | 53, 88, 123, 389, 464 |
| `WAZUH_SERVER` | Host(s) | `<SIEM_IP>` |
| `WAZUH_PORTS` | Port(s) | 1514, 1515 |
| `MONITOR_PORTS` | Port(s) | Web interface ports of monitored systems |

## Rule pattern for a standard zone (VLANs 20, 30 and 40)

Rules are evaluated top down; first match wins.

| Order | Action | Protocol | Source | Destination | Purpose |
|---|---|---|---|---|---|
| 1 | Pass | ICMP | zone net | zone gateway | Ping the gateway |
| 2 | Pass | TCP/UDP 53 | zone net | zone gateway | DNS to the firewall |
| 3 | Block, log | any | zone net | `PRIVATE_NETS` | No access to other zones or the upstream network |
| 4 | Pass | any | zone net | any | Internet access |

## Clients zone (VLAN 20): exceptions above the block rule

| Action | Protocol | Destination | Port | Description |
|---|---|---|---|---|
| Pass | TCP | `DC_SERVERS` | `AD_TCP` | Clients to domain controller, AD over TCP |
| Pass | UDP | `DC_SERVERS` | `AD_UDP` | Clients to domain controller, AD over UDP |
| Pass | TCP | `WAZUH_SERVER` | `WAZUH_PORTS` | Agent to manager |

DHCP options on the zone hand out the domain controller as DNS server and the domain name.

## Attack lab (VLAN 99)

| Order | Action | Protocol | Destination | Purpose |
|---|---|---|---|---|
| 1 | Pass | ICMP | zone gateway | Prove the zone is alive |
| 2 | Block, log | any | any | No DNS, no internet, no other zones |

## Verification

Each zone was tested with real traffic from the Alpine test VM by changing only its VLAN tag, then checking DHCP, gateway ping, internet ping, DNS and a ping to the servers zone gateway. The expected result for every zone except Servers is: gateway reachable, other zones blocked.
