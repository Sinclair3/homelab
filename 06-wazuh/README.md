# 06 SOC lab: Wazuh SIEM

Status: **Experimental**. Collection is verified; detection testing is under way and no detection coverage figures are claimed yet. Case study: https://marvinsinclair.com/homelab/wazuh/

## Components

| Component | Detail |
|---|---|
| Manager, indexer and dashboard | Wazuh 4.14 all in one on Ubuntu 24.04, Security zone |
| Agents | Domain controller and Windows 11 client |
| Windows telemetry | Security log (audit policy in [04-active-directory](../04-active-directory/audit-policy.md)), Sysmon with the SwiftOnSecurity configuration, PowerShell Operational |

## Files

| File | Where it goes | Purpose |
|---|---|---|
| [agent.conf](agent.conf) | Manager, agent group `default` | Adds the Sysmon and PowerShell Operational channels for Windows agents |
| [local_rules.xml](local_rules.xml) | `/var/ossec/etc/rules/local_rules.xml` | Stores every Sysmon event as a level 3 alert, because the built in Sysmon rules are level 0 |
| [wazuh-manager-override.conf](wazuh-manager-override.conf) | `/etc/systemd/system/wazuh-manager.service.d/override.conf` | Longer start timeout; the manager timed out on cold boots and left the SIEM blind |
| [detection-test-plan.md](detection-test-plan.md) | Reference | Harmless ATT&CK technique tests and the searches used to check them |

## Lessons recorded

* Agents subscribe to event channels at start up. A channel created later, such as Sysmon's, is not read until the agent restarts.
* Storing every Sysmon event raises alert volume and index size. High and critical levels are unaffected, but disk use on the SIEM is watched.
