#timeout 40
systemctl reset-failed fpv-backup 2>/dev/null
printf '{"state":"running","pct":0,"stage":"Starting","at":%s}\n' "$(date +%s)" > /run/fpv-backup.json
systemd-run --unit=fpv-backup --collect --property=Nice=10 /bin/bash /opt/fpv/fullbackup.sh --no-rec 2>&1 | tail -1
sleep 15; cat /run/fpv-backup.json; systemctl is-active fpv-backup
echo "[100%] done"
