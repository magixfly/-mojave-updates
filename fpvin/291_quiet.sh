#timeout 60
# Stops the daily background jobs that write to the card by themselves. Nothing at boot level.
# Way back: systemctl enable --now apt-daily.timer apt-daily-upgrade.timer man-db.timer dpkg-db-backup.timer e2scrub_all.timer logrotate.timer
T="apt-daily.timer apt-daily-upgrade.timer man-db.timer dpkg-db-backup.timer e2scrub_all.timer logrotate.timer"
echo "== before"; for t in $T; do echo "$t $(systemctl is-enabled $t 2>&1) $(systemctl is-active $t 2>&1)"; done
systemctl disable --now $T 2>&1 | tail -3
echo "== after"; for t in $T; do echo "$t $(systemctl is-enabled $t 2>&1) $(systemctl is-active $t 2>&1)"; done
echo "== timers left"; systemctl list-timers --all --no-pager --plain --no-legend | awk '{print $(NF-1)}' | tr '\n' ' '; echo
echo "== fpv services"; systemctl is-active fpv-bridge fpv-mediamtx fpv-remote fpv-stickpage tailscaled | tr '\n' ' '; echo
echo "[100%] done"
