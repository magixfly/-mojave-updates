#timeout 600
echo "--- connections before ---"; nmcli -t -f NAME,TYPE,DEVICE,AUTOCONNECT-PRIORITY connection show
echo "--- LTE stick profile fpv-lte: any USB network card, after Wi-Fi (metric 700) ---"
nmcli -t -f NAME connection show | grep -qx fpv-lte || nmcli connection add type ethernet con-name fpv-lte ifname '*' \
  match.driver "rndis_host cdc_ether cdc_ncm" ipv4.method auto ipv4.route-metric 700 ipv6.route-metric 700 \
  connection.autoconnect yes connection.autoconnect-priority 50
for c in $(nmcli -t -f NAME,DEVICE connection show --active | awk -F: '$2=="eth1"{print $1}'); do [ "$c" != fpv-lte ] && nmcli connection down "$c" >/dev/null 2>&1; done
nmcli connection up fpv-lte >/dev/null 2>&1; sleep 6
nmcli -t -f NAME,DEVICE,STATE connection show --active; ip -4 route show default
echo "--- keep the journal over restarts ---"
mkdir -p /var/log/journal && systemd-tmpfiles --create --prefix /var/log/journal && systemctl restart systemd-journald && echo ok
echo "--- Tailscale (login: you type 'sudo tailscale up' at the Pi) ---"
command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh >/tmp/ts.log 2>&1; tailscale version | head -1
echo "--- check ---"
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote | tr '\n' ' '; echo
grep -E "^video_(width|height|fps|bitrate_kbps)|^control_mode" /boot/firmware/fpv-config.txt
grep -E "^dtoverlay=(imx290|disable-bt)|^enable_uart|^gpu_mem" /boot/firmware/config.txt; cat /boot/firmware/cmdline.txt
ls -la /dev/serial0; vcgencmd get_throttled; df -h / | tail -1
echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;print(json.load(sys.stdin).get("state"))')"
echo "[100%] done"
