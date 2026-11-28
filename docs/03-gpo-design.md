# GPO Design

| GPO | Linked to | Purpose |
|---|---|---|
| GPO-Domain-Password-Lockout | Domain root | Password complexity, length, lockout threshold |
| GPO-HR-Map-Network-Drive | OU=HR | Maps `H:` to `\\DC01\HR` |
| GPO-IT-Map-Network-Drive | OU=IT | Maps drive to `\\DC01\IT` |
| GPO-Sales-Map-Network-Drive | OU=Sales | Maps drive to `\\DC01\Sales` |
| GPO-Finance-Map-Network-Drive | OU=Finance | Maps drive to `\\DC01\Finance` |
| GPO-Corporate-Wallpaper | OU=Workstation | Sets a standard desktop wallpaper |
| GPO-Corporate-ScreenLock | OU=Workstation | Locks screen after idle timeout |
| GPO-Finance-HR-Sales-Restrict-Control-Panel | OU=Finance, HR, Sales | Blocks Control Panel access for non-IT staff |
| GPO-Workstations-USB-Restriction | OU=Workstation | Blocks USB storage devices |
| GPO-Domain-Controller-Audit | OU=Domain Controllers | Enables audit logging on DCs |
| GPO-Advanced-Audit-Policy | Domain root | Account management, logon/logoff auditing |
| GPO-NTLM-Audit | Domain root | Audits NTLM authentication (see note below) |
| GPO-NetBIOS-Hardening | Domain root | Disables NetBIOS over TCP/IP via startup script |
| GPO-LLMNR-Hardening | Domain root | Disables LLMNR |
| GPO-Windows-Laps | OU=Workstation | Deploys LAPS policy |

## AGDLP model used for file share access

Accounts → Global groups (GG_HR, GG_IT, GG_Sales, GG_Finance) → Domain local
groups (DL_HR_Modify, DL_IT_Modify, DL_Sales_Modify, DL_Finance_Modify) →
NTFS permission on the matching share.

This is the standard Microsoft-recommended model for a single-domain setup.
I used it mainly because it's what you'd actually see in a real environment,
not because the lab needed that level of indirection for 4 departments — but
that's kind of the point of practicing it here.

## Note on GPO-NTLM-Audit

This GPO currently audits NTLM authentication events — it logs where NTLM
is still being used, it doesn't block or restrict NTLM yet. Full NTLM
restriction (forcing Kerberos-only where possible) would be a next step;
documenting it as "audit" here rather than overstating it as "restricted."

## Testing

Every GPO was verified on WIN11-01 with:

```powershell
gpresult /r /scope computer
```

![gpresult output](../Screenshots/gpo-list-workstation.png)

and cross-checked against the exported HTML reports in `gpo-exports/`.