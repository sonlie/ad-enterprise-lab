# Hardening

## Baseline

Ran PingCastle before making any changes to get a real starting point
rather than assuming what needed fixing:

![PingCastle before](../screenshots/phase6-pingcastle-before.png)

Domain Risk Level: **50/100**
- Stale Objects: 40/100 (10 rules matched)
- Privileged Accounts: 50/100 (5 rules matched)
- Anomalies: 35/100 (11 rules matched)
- Trusts: 0/100 (not applicable, single domain)

## Stale Objects — fixed

| Rule | Points | Fix applied |
|---|---|---|
| LAN Manager Auth Level allows NTLMv1/LM | 15 | Set "Network security: LAN Manager authentication level" to "Send NTLMv2 response only. Refuse LM & NTLM" |
| Service account without AES support | 10 | Enabled AES128/AES256 Kerberos encryption on the affected account |
| Non-admin users can add up to 10 computers to the domain | 10 | Set `ms-DS-MachineAccountQuota` to 0 |
| Subnet declaration incomplete | 5 | Declared the `10.0.0.0/24` subnet in AD Sites and Services |

![LAN Manager auth level](../screenshots/phase6-ntlm-authlevel-gpo.png)
![Service account AES support](../screenshots/phase6-service-account-aes.png)
![MachineAccountQuota set to 0](../screenshots/phase6-machineaccountquota.png)
![AD Sites subnet declared](../screenshots/phase6-ad-sites-subnet.png)

## Privileged Accounts — fixed

| Rule | Points | Fix applied |
|---|---|---|
| Admin accounts missing "sensitive, cannot be delegated" flag | 20 | Enabled that flag on both admin accounts |
| AD Recycle Bin not enabled | 10 | Enabled AD Recycle Bin |
| Schema Admins group not empty | 10 | Removed the standing member |
| Admins not in Protected Users group | 10 | Added both admin accounts to Protected Users |

![Admin sensitive flag](../screenshots/phase6-admin-sensitive-flag.png)
![Recycle Bin enabled](../screenshots/phase6-recyclebin-enabled.png)
![Schema Admins empty](../screenshots/phase6-schemaadmins-empty.png)
![Protected Users members](../screenshots/phase6-protectedusers-members.png)

## Anomalies — fixed

| Rule | Points | Fix applied |
|---|---|---|
| Last AD backup 9+ days ago | 15 | Set up a recurring backup schedule instead of one-off manual backup |
| Audit policy on DCs not collecting key events | 10 | Enabled advanced audit policy via GPO |
| LDAP authentication without signature enforcement | 5 | Set "Domain controller: LDAP server signing requirements" to Require Signing |
| Hardened Paths modified to lower security level | 5 | Reverted UNC Hardened Paths GPO setting to secure default |

![Backup schedule](../screenshots/phase6-backup-schedule.png)
![Audit policy](../screenshots/phase6-auditpol-policy.png)
![LDAP signing required](../screenshots/phase6-ldap-signing-required.png)
![Hardened Paths reverted](../screenshots/phase6-hardenedpaths-default.png)

## Additional hardening (not scored by PingCastle, done anyway)

- Disabled SMBv1
- Installed Sysmon on DC01 and WIN11-01 with a non-default config

![SMB1 disabled](../screenshots/phase6-smb1-disabled.png)
![Sysmon running on DC01](../screenshots/phase6-sysmon-dc01-running.png)
![Sysmon events on WIN11-01](../screenshots/phase6-sysmon-win11-events.png)

## Result

![PingCastle after](../screenshots/phase6-pingcastle-after.png)

Domain Risk Level: **10/100**
- Stale Objects: 10/100
- Privileged Accounts: 0/100
- Anomalies: 0/100

## What I'd still do with more time

- Move NTLM from audit-only to fully restricted
- Tier the admin accounts properly (separate Tier 0 account)