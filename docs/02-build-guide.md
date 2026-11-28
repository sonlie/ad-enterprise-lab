# Build Guide

This is roughly the order I actually did things in, not a cleaned-up ideal
version. A couple of steps I had to redo — noted where that happened.

## 1. Domain setup

Installed Windows Server 2022 on DC01, static IP, then:

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "corp.local" -DomainNetbiosName "CORP" -InstallDns
```

Verified with `Get-ADDomain`.

![Get-ADDomain output](../Screenshots/phase1-get-addomain.png)

Joined WIN11-01 to the domain next — straightforward, confirmed with the
"Welcome to the corp.local domain" dialog and a login as `CORP\Administrator`.

![Join domain](../Screenshots/phase1-win11-join-domain.png)
![Login screen](../Screenshots/phase1-login-corp-administrator.png)

Checked DNS and connectivity before moving on:

```powershell
nslookup corp.local
nltest /dsgetdc:corp.local
ping 10.0.0.1
```

![DNS and connectivity](../Screenshots/phase1-dns-connectivity-test.png)

## 2. OUs, users, groups

Created the OU structure (see `01-architecture.md`), then wrote
`New-BulkUsers.ps1` to read `users.csv` and create accounts with
`New-ADUser`.

![Bulk user creation](../Screenshots/phase2-bulkusers-script-success.png)

Created the four department groups and added members with
`New-Groups-Backup.ps1`:

![Group membership counts](../Screenshots/phase2-group-member-counts.png)
![Full user list](../Screenshots/phase2-all-users-list.png)

## 3. Group Policy

Built out GPOs for password policy, drive mapping per department, device
restriction, and screen lock. Linked them to the right OUs, confirmed with
`gpresult /r` on a test client, then exported HTML reports for each GPO.


![GPO list overall](../Screenshots/phase3-gpo-list2.png)
![Exported GPO reports](../Screenshots/phase3-gpo-reports-exported.png)

## 4. File shares and permissions

Shares live on DC01 under `\\DC01\HR`, `\\DC01\IT`, `\\DC01\Sales`,
`\\DC01\Finance`. Followed AGDLP — domain local groups hold the NTFS
permission, department global groups are nested into those.

Tested both directions: a user in HR mapping their drive and opening it,
and the same user getting denied on a folder they shouldn't see.

![Access denied on wrong share](../Screenshots/phase4-share-access-denied.png)
![Access granted on correct share](../Screenshots/phase4-share-access-granted.png)

## 5. DC02, backup/restore, LAPS

Promoted DC02 as a replica, checked replication was clean:

![Clean replsummary](../Screenshots/phase5-replsummary-clean.png)

(Hit a DNS-related replication error along the way — see
`05-lessons-learned.md`.)

Ran a Windows Server Backup of DC01's system state, then tested restoring
it onto a cloned VM to make sure the backup was actually usable, not just
"the job said success":

![Backup completes](../Screenshots/phase5-backup-systemstate-success.png)
![Restore completes](../Screenshots/phase5-restore-success.png)
![Event log confirms backup/restore](../screenshots/phase5-backup-restore-eventlog.png)

Set up LAPS last, confirmed it's rotating and retrievable:

![LAPS password retrieved](../Screenshots/phase5-laps-password-retrieved.png)
![LAPS event log](../Screenshots/phase5-laps-policy-eventlog.png)

## 6. Hardening

Covered in detail in `04-hardening.md`.