# 05 Monitoring dashboard

Homepage and Uptime Kuma in Docker inside an unprivileged Debian 12 container. Case study: https://marvinsinclair.com/homelab/dashboard/

## What is monitored

| Check | Why |
|---|---|
| Internet | Separates an upstream outage from a lab fault |
| DNS: firewall resolver and DNS: Active Directory | Separate checks, so a single failure points to one service |
| Hypervisor, firewall and SIEM web interfaces | Administration paths |
| Domain controller and Wazuh manager | Core services |

All monitors check every 60 seconds and retry twice before alerting. The retries were added after the Active Directory DNS check flapped four times in ten minutes and sent four alerts for one short problem.

Integrations use read only API tokens. Location widgets (weather, regional calendars) are hidden before any screenshot is published.

## Phone alerts

[kuma-bark-template.liquid](kuma-bark-template.liquid) is the Uptime Kuma notification body used with the Bark push service. It gives each monitor a specific message when it goes down, so the alert says what to check rather than only what failed.
