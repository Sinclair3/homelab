# 03 Mirrored ZFS storage

Status: **Operational**. The mirror is healthy and in daily use; drive temperature at idle is an open item. Case study: https://marvinsinclair.com/homelab/zfs/

## Design

| Item | Setting |
|---|---|
| Layout | Two 3 TB SAS drives, one mirror vdev, about 2.7 TB usable |
| ashift | 12 (4K sectors) |
| Compression | On |
| atime | Off |
| Scrub | Debian default cron, second Sunday of each month |
| Workload | Domain controller disk |

## Read only health checks

```bash
zpool status -v <POOL>
zpool list
zfs get compression,atime <POOL>
smartctl -H /dev/sdX
smartctl -A /dev/sdX | grep -i -E "Current Drive Temperature|Temperature_Celsius"
```

Inspect before creating anything: in this lab the pool already existed on the drives, and creating a new one would have destroyed it.

## Open item

Both drives idle at 48 to 49 °C against a 50 °C limit. Planned fix: check the bezel, drive blanks and air shroud, then raise the minimum fan offset in the server management controller. Fixed speed IPMI fan commands are avoided because they disable automatic fan control.

A mirror is not a backup. Backups are covered in [08-backup](../08-backup).
