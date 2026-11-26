# Architecture

## Domain

- Domain name: `corp.local`
- NetBIOS: `CORP`
- Forest/domain functional level: Windows Server 2016 (default from the eval ISO, never raised it)

## Machines

| Host | Role | OS | IP |
|---|---|---|---|
| DC01 | Primary DC, DNS, DHCP, file shares | Windows Server 2022 | 10.0.0.1 |
| DC02 | Replica DC | Windows Server 2022 | 10.0.0.2 |
| WIN11-01 | Domain-joined client, RSAT | Windows 11 Enterprise (eval) | 10.0.0.100-10.0.0.101 (DHCP) |

Originally planned a separate file server VM, but with 16GB RAM on the host
I ended up hosting the department shares directly on DC01 instead of
standing up a dedicated FS01. Noted as a deliberate tradeoff, not an
oversight — see `04-hardening.md` / lessons-learned for the RAM math.

## OU Structure

```
corp.local
└── OU=corp
    ├── OU=Domain Controllers (default)
    ├── OU=HR
    ├── OU=IT
    ├── OU=Sales
    ├── OU=Finance
    ├── OU=Servers
    └── OU=Workstation
```

Note: everything sits under a top-level `OU=corp` rather than directly off
the domain root. Not strictly necessary for a lab this size, but it's closer
to how a real org usually structures OUs (one top-level container, then
department OUs under it), so I kept it.

## Groups

Global security groups, one per department, members added by the
provisioning script:

| Group | Members |
|---|---|
| GG_HR | 24 |
| GG_IT | 26 |
| GG_Sales | 25 |
| GG_Finance | 25 |

Access to file shares goes through the AGDLP model — see `03-gpo-design.md`
for how the domain local groups and NTFS permissions are laid out.

## Network

Single internal network (`10.0.0.0/24`), DHCP scope handed out by DC01,
no internet access by design — this is a closed lab, not meant to reach
the internet except where I temporarily bridged a VM to pull down tools
(Sysmon, PingCastle).