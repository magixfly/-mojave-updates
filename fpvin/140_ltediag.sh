#timeout 120
echo "boot: $(uptime -s)   now: $(date '+%F %T')"
echo "--- boots known to the journal ---"; journalctl --list-boots --no-pager 2>&1 | tail -4
echo "--- previous boot (the one on the field, if it was saved) ---"
journalctl -b -1 --no-pager -o short 2>/dev/null | grep -iE "eth1|rndis|usb 1-|NetworkManager.*(fpv-lte|eth1|wlan0)|tailscale.*(DERP|netcheck|link)|under-voltage|voltage" | tail -40 | cut -c1-170
echo "--- this boot: stick ---"
lsusb | grep -i 1286; ip -br addr show eth1 2>&1; ip -4 route show default
nmcli -t -f NAME,DEVICE,STATE connection show --active
journalctl -b --no-pager | grep -iE "eth1|rndis|fpv-lte" | head -15 | cut -c1-170
vcgencmd get_throttled
echo "--- keep the journal over restarts from now on ---"
if [ ! -d /var/log/journal ]; then mkdir -p /var/log/journal && systemd-tmpfiles --create --prefix /var/log/journal && systemctl restart systemd-journald && echo "persistent journal switched on"; else echo "journal already persistent"; fi
grep -E "^#?Storage" /etc/systemd/journald.conf
echo "[100%] done"
