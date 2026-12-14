#!/bin/bash
# Lab backup: runs from lab-backup.timer. One successful backup per 20 hours.
STAMP=/var/lib/lab-backup/last-success
BARK=$(cat /root/.bark-url 2>/dev/null)
notify(){ [ -n "$BARK" ] && curl -s -m 10 -X POST -H 'Content-Type: application/json' \
  -d "{\"title\":\"$1\",\"body\":\"$2\",\"group\":\"lab\"}" "$BARK" >/dev/null; }
mkdir -p /var/lib/lab-backup
if ! mountpoint -q /mnt/labbackup; then
  [ -f /run/lab-backup-warned ] || { notify "Lab backup skipped" "Backup drive not connected"; touch /run/lab-backup-warned; }
  exit 0
fi
if [ -f "$STAMP" ] && [ $(( $(date +%s) - $(stat -c %Y "$STAMP") )) -lt 72000 ]; then exit 0; fi
notify "Lab backup started" "Do not shut down until it finishes"
start=$(date +%s)
if vzdump --all 1 --storage labbackup --mode snapshot --compress zstd --quiet 1; then
  touch "$STAMP"
  mins=$(( ($(date +%s) - start) / 60 ))
  used=$(du -sh /mnt/labbackup/LabBackups | cut -f1)
  free=$(df -h --output=avail /mnt/labbackup | tail -1 | tr -d ' ')
  notify "Lab backup done" "Finished in ${mins} min. Backups use ${used}, drive has ${free} free. Safe to shut down."
else
  notify "Lab backup FAILED" "Check Datacenter, Backup, task log"
  exit 1
fi
