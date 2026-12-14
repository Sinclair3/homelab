# Sanitisation policy

Every file and screenshot published from the lab is reviewed against this list first.

## Removed or replaced

| Item | Treatment |
|---|---|
| Passwords, API tokens, notification URLs, private keys, certificates | Never published. Scripts read secrets from root only files that are not in the repository |
| IPv4 and IPv6 addresses, subnets, MAC addresses | Replaced with placeholders such as `<DC_IP>` or `x.x.x.x` |
| Hostnames and the Active Directory domain name | Replaced with role names (domain controller, client, SIEM) and `corp.example` |
| Disk serial numbers, drive UUIDs, service tags | Replaced with `disk-xxxx` or removed |
| Location details (weather widgets, regional calendars, building network names) | Removed or hidden before capture |

## How screenshots are sanitised

Web pages are sanitised in the browser before capture: a script replaces every address and hostname on the page, and location widgets are hidden. Terminal output is sanitised at source, for example by piping through `sed` to mask disk identifiers. Every image is then checked by eye before it is published.
