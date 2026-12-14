# 04 Active Directory and Group Policy

Windows Server 2022 domain controller in the Servers zone and a Windows 11 member in the Clients zone. Case study: https://marvinsinclair.com/homelab/active-directory/

## Directory structure

| Object | Type | Location |
|---|---|---|
| LAB | Organisational unit | Domain root, with Users, Computers and Groups below it |
| Test user | User | LAB, Users |
| Lab-Staff | Global security group | LAB, Groups |

## Firewall access for clients

Clients reach the domain controller on Active Directory ports only (see the `AD_TCP` and `AD_UDP` aliases in [02-opnsense](../02-opnsense)). Domain controller discovery can be tested from any zone with:

```bash
nslookup -type=srv _ldap._tcp.dc._msdcs.<DOMAIN>
```

## Group Policy

| GPO | Linked to | Purpose |
|---|---|---|
| Logon banner | LAB, Computers | Authorised use notice before sign in |
| LAB - Audit Policy | Domain Controllers and LAB, Computers | Advanced audit policy for the SIEM, see [audit-policy.md](audit-policy.md) |
| Default Domain Policy (changed) | Domain | Account lockout threshold added after a password guessing exercise showed the default was 0, which never locks out |

## Time

Domain members take time from the domain controller. The domain controller itself is configured as the reliable source:

```powershell
w32tm /config /manualpeerlist:"<NTP_SERVER>" /syncfromflags:manual /reliable:yes /update
net stop w32time; net start w32time
w32tm /resync
w32tm /query /status
```
