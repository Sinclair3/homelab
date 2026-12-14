# Detection test plan

Status: planned. Results will be added once the tests have been run. All commands are harmless and step 4 removes what it creates. Run on the domain client as a standard domain user, about one minute apart, noting the time of each.

| # | Technique (MITRE ATT&CK) | Command | Expected evidence |
|---|---|---|---|
| 1 | Discovery (T1033, T1087, T1069, T1018) | `whoami /all`; `net user /domain`; `net group "Domain Admins" /domain`; `nltest /dclist:<DOMAIN>` | Sysmon event 1 and Security 4688 with command lines |
| 2 | Obfuscated PowerShell (T1027, T1059.001) | `powershell -NoProfile -EncodedCommand VwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAnAEwAMQAzAGQAIABoAGEAcgBtAGwAZQBzAHMAIAB0AGUAcwB0ACcA` (decodes to `Write-Output 'L13d harmless test'`) | Encoded command line in Sysmon 1; decoded text in PowerShell 4104 |
| 3 | Ingress tool transfer with a built in binary (T1105) | `certutil -urlcache -split -f https://<ANY_PUBLIC_SITE> "$env:TEMP\l13d.txt"` | Sysmon 1, 3 (network) and 11 (file create) |
| 4 | Persistence through a scheduled task (T1053.005) | `schtasks /create /tn "L13dTest" /tr "notepad.exe" /sc onlogon /f`, then `schtasks /delete /tn "L13dTest" /f` and `Remove-Item "$env:TEMP\l13d.txt"` | Sysmon 1 with `/create` |

## Searches in Wazuh (Threat Hunting, last hour, client agent)

```
data.win.eventdata.commandLine:*EncodedCommand*
data.win.eventdata.commandLine:*certutil*
data.win.eventdata.commandLine:*schtasks*
data.win.system.eventID:4104
rule.level >= 10
```

The last search shows which techniques Wazuh flags on its own. Any technique that is only visible as raw telemetry becomes a candidate for a custom rule.
