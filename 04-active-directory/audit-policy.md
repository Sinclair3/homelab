# GPO: LAB - Audit Policy

Computer Configuration, Policies.

| Setting | Value |
|---|---|
| Credential Validation; Kerberos Authentication Service; Kerberos Service Ticket Operations | Success and Failure |
| Security Group Management; Computer Account Management | Success |
| User Account Management | Success and Failure |
| Directory Service Changes | Success |
| Logon | Success and Failure |
| Logoff; Account Lockout; Special Logon | Success |
| Process Creation | Success |
| Audit Policy Change | Success and Failure |
| Authentication Policy Change; Security State Change; Security System Extension | Success |
| Security Options: Force audit policy subcategory settings to override category settings | Enabled |
| Audit Process Creation: Include command line in process creation events | Enabled |
| PowerShell: Script Block Logging | Enabled (invocation logging off) |
| PowerShell: Module Logging | Enabled, modules `*` |
| Event Log: Maximum security log size | 524,288 KB |

Verification: `gpupdate /force`, then `auditpol /get /category:*` on each machine. Process creation events (4688) arriving in the SIEM from the client also confirm that the GPO applies there.
