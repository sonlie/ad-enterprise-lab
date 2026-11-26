# Lessons Learned

## 1. AD Replication Failure — DNS Misconfiguration

**Issue:** `repadmin /replsummary` reported replication errors between DC01
and DC02:
```
Error contacting server CN=NTDS Settings,CN=DC02...
(network error): -2146893022
The target principal name is incorrect.
```

**Root cause:** DNS misconfiguration — DC02 was not resolving/registering
correctly against the domain's DNS zone, so Kerberos authentication between
the two DCs failed (wrong SPN resolution).

**Fix:** Corrected DNS configuration on DC02 (verified DNS client settings
and zone records), then re-ran `repadmin /replsummary` to confirm clean
replication.

**Lesson:** In a multi-DC environment, DNS is the first thing to verify when
replication fails — most AD replication issues trace back to DNS, not AD
itself. Always check `nslookup`/`Get-DnsServerZone` on every DC before
digging into Kerberos or AD-specific causes.

## 2. Always Snapshot/Backup Before Risky Changes

**Practice adopted:** Before any change that could break the domain (schema
changes, GPO changes, promoting/demoting a DC, testing restore), take a VM
snapshot or a `wbadmin` system state backup first.

**Why it mattered:** This made it safe to test destructive scenarios (like
the backup/restore test on a cloned DC) without risking the working lab —
any failed experiment could be rolled back immediately instead of rebuilding
the domain from scratch.

**Lesson:** Snapshot before you touch anything that isn't trivially
reversible. The few minutes it costs is far cheaper than redoing hours of
setup after a bad change.