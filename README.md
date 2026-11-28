# Active Directory Enterprise Lab

A portfolio project simulating a 100-employee company's Active Directory
environment — built, hardened, and documented end-to-end on a single
16GB-RAM laptop using VirtualBox.

## Overview

This lab models the core responsibilities of an enterprise AD/IT support
role: domain setup, user/group lifecycle automation, Group Policy
management, file server RBAC, disaster recovery (backup/restore, DC
replication, LAPS), and security hardening — all documented with real
screenshots and real troubleshooting.

**Domain:** `corp.local`

```
Host (VirtualBox) - Internal Network
|
+-- DC01      Windows Server 2022   AD DS, DNS, DHCP (Primary DC)
+-- DC02      Windows Server 2022   Replica DC
+-- FS01      Windows Server 2022   File Server, GPO drive mapping
+-- WIN11-01  Windows 11 Ent eval   Domain-joined client
```

## Key Results

- Built a 100-user AD domain with OUs, security groups, and PowerShell-based
  bulk user/group provisioning
- Implemented 5+ Group Policy Objects (password policy, drive mapping,
  device restriction, screen lock) and RBAC using the AGDLP model
- Set up DC replication, tested full backup/restore of AD System State on
  a cloned DC, and deployed LAPS for randomized local admin passwords
- Hardened the domain per CIS-aligned practices (disabled SMBv1, audited
  NTLM, disabled NetBIOS/LLMNR, deployed Sysmon) — **reduced PingCastle
  Domain Risk Level from 50/100 to 10/100**

## Repo Structure

```
ad-enterprise-lab/
├── docs/
│   ├── 01-architecture.md
│   ├── 02-build-guide.md
│   ├── 03-gpo-design.md
│   ├── 04-hardening.md
│   └── 05-lessons-learned.md
├── scripts/
│   ├── New-BulkUsers.ps1
│   ├── New-Groups.ps1
│   ├── Disable-User.ps1
│   └── users.csv
├── gpo-exports/
├── configs/
│   └── sysmon-config.xml
├── screenshots/
└── diagrams/
```

## Documentation

- [Architecture](docs/01-architecture.md) — domain design, OU structure, network layout
- [Build Guide](docs/02-build-guide.md) — step-by-step setup, from domain promotion to client join
- [GPO Design](docs/03-gpo-design.md) — policies implemented and their purpose
- [Hardening](docs/04-hardening.md) — CIS-aligned changes, PingCastle before/after
- [Lessons Learned](docs/05-Lessons-Learned.md) — real issues hit and how they were debugged

## Why This Project

Built to demonstrate practical, hands-on AD administration skills for an
entry-level IT support role — not just configuration, but troubleshooting:
every documented fix (a failed automation script, a DNS-caused replication
error, a misconfigured Sysmon path) came from an actual issue encountered
during the build, not a scripted demo.