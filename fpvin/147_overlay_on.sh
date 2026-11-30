#timeout 600
set -e
echo "--- boot partition must never block the start ---"
sed -i -E '/\/boot\/firmware/ s/(vfat[[:space:]]+)defaults([[:space:]])/\1defaults,nofail\2/' /etc/fstab; grep boot/firmware /etc/fstab
echo "--- Tailscale keys: copy into the protected system once a day ---"
cat > /etc/systemd/system/fpv-persist-ts.service <<'U'
[Unit]
Description=Mojave FPV: keep Tailscale state over a restart (write-protected system)
[Service]
Type=oneshot
ExecStart=/usr/bin/python3 /opt/fpv/persist.py /var/lib/tailscale
U
cat > /etc/systemd/system/fpv-persist-ts.timer <<'U'
[Unit]
Description=Mojave FPV: keep Tailscale state daily
[Timer]
OnBootSec=15min
OnUnitActiveSec=1d
[Install]
WantedBy=timers.target
U
systemctl daemon-reload; systemctl enable fpv-persist-ts.timer >/dev/null 2>&1; echo timer ok
sync
echo "--- switch on the overlay file system (system write-protected, changes go to memory) ---"
raspi-config nonint do_overlayfs 0 2>&1 | tail -5
echo "cmdline: $(cat /boot/firmware/cmdline.txt)"
ls -la /boot/firmware/initramfs8 2>/dev/null | head -1
set +e
echo "--- restart in 90 s (after this result is uploaded) ---"
systemd-run --on-active=90 --unit=fpv-reboot-147 systemctl reboot >/dev/null 2>&1 && echo "reboot scheduled"
echo "[100%] done"
