# 08 Backup and recovery

Every guest is backed up to an external USB drive, started by the server booting rather than by the clock, because the lab is switched off most nights. Case study: https://marvinsinclair.com/homelab/backup/

## How it works

1. [lab-backup.timer](lab-backup.timer) fires 20 minutes after boot, then checks hourly.
2. [lab-backup.sh](lab-backup.sh) exits quietly if the last successful backup is less than 20 hours old, so each working session gets one backup.
3. If the drive is not mounted it sends one phone warning per boot and exits, so the host disk never fills up by accident.
4. Otherwise it runs `vzdump` for all guests in snapshot mode with zstd compression and sends a phone alert with the run time, space used and free space.

The Proxmox storage is defined with `is_mountpoint`, so a job fails cleanly when the drive is absent, and keeps the last three backups per guest:

```bash
pvesm add dir labbackup --path /mnt/labbackup/LabBackups --content backup \
  --is_mountpoint /mnt/labbackup --prune-backups keep-last=3
```

The drive is mounted by UUID with `nofail`, so the server still boots without it:

```
UUID=<DRIVE_UUID> /mnt/labbackup ntfs3 defaults,nofail,noatime,x-systemd.device-timeout=10s 0 0
```

The notification URL is read from a root only file (`/root/.bark-url`, mode 600) and is not part of this repository.

## Proof

A backup is only trusted once it has been restored. The domain controller was restored to a new VM ID on an isolated network, its directory, DNS and CA services were confirmed running, and the copy was then deleted. Restored servers are always isolated before their first boot, so they cannot conflict with the live domain.

## Known limits

* Backups are not encrypted and include the directory database and the CA private key, so the drive is kept physically secure.
* The drive is the only backup target. An encrypted off site copy of the critical items is planned.
