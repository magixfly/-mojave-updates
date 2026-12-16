#timeout 120
cat > /usr/local/sbin/fpv-wifi-retry <<'S'
#!/bin/sh
# Mojave FPV: Wi-Fi is switched on but not connected (e.g. the router refused the first try after a start and
# NetworkManager gave up) -> try again. Does nothing while Wi-Fi is switched off ("4G only") or already connected.
[ "$(nmcli -t -f WIFI radio 2>/dev/null)" = "enabled" ] || exit 0
S=$(nmcli -t -f DEVICE,STATE dev 2>/dev/null | sed -n 's/^wlan0://p')
[ "$S" = "disconnected" ] || exit 0
logger -t fpv-wifi-retry "wlan0 is disconnected - trying to connect again"
timeout 40 nmcli device connect wlan0 >/dev/null 2>&1 && logger -t fpv-wifi-retry "connected" || logger -t fpv-wifi-retry "no known Wi-Fi in reach (or refused again)"
S
chmod 755 /usr/local/sbin/fpv-wifi-retry
cat > /etc/systemd/system/fpv-wifi-retry.service <<'S'
[Unit]
Description=Mojave FPV - connect the Wi-Fi again if it gave up
After=NetworkManager.service

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/fpv-wifi-retry
S
cat > /etc/systemd/system/fpv-wifi-retry.timer <<'S'
[Unit]
Description=Mojave FPV - look every minute whether the Wi-Fi gave up

[Timer]
OnBootSec=45
OnUnitActiveSec=60
AccuracySec=5

[Install]
WantedBy=timers.target
S
systemctl daemon-reload; systemctl enable --now fpv-wifi-retry.timer 2>&1 | tail -1
for c in "netplan-wlan0-Optimus Prime" XVII; do nmcli con modify "$c" connection.autoconnect-retries 0 2>&1 | tail -1; done
systemctl list-timers fpv-wifi-retry.timer --no-legend | cut -c1-100; systemctl start fpv-wifi-retry.service; systemctl is-failed fpv-wifi-retry.service
nmcli -t -f DEVICE,STATE,CONNECTION dev | grep -E "wlan0|eth0"
echo "restart of the Pi in 40 s (network cable stays plugged as the safety line)"
systemd-run --on-active=40 --unit=fpv-reboot-194 systemctl reboot >/dev/null 2>&1
echo "[100%] done"
