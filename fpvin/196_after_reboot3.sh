#timeout 300
uptime -s; free -m | sed -n 2p
echo "--- Wi-Fi after this start ---"
ip -4 -br addr | grep -E "wlan0|eth0"
journalctl -b --no-pager | grep -E "fpv-wifi-retry|wlan0\): Activation: (successful|failed)|state change: .*-> (activated|failed)" | grep -E "wlan0|fpv-wifi" | cut -c1-16,40-170 | tail -10
journalctl -b -u wpa_supplicant --no-pager | grep -c "ASSOC-REJECT" | sed 's/^/refusals by the router since start: /'
echo "--- system ---"
echo "running services: $(systemctl list-units --type=service --state=running --no-legend | wc -l); processes of user1: $(ps -u user1 --no-headers 2>/dev/null | wc -l); desktop helpers: $(ps -eo args | grep -c -E '^/usr/bin/(pipewire|wireplumber)')"
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote NetworkManager tailscaled ssh avahi-daemon fpv-wifi-retry.timer | tr '\n' ' '; echo
systemctl --failed --no-legend | head -5; curl -s -m 5 -o /dev/null -w "cockpit -> %{http_code}\n" http://localhost:8080/
timeout 20 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1 | sed 's/^/main camera: /'
P=$(for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came" $d/product && basename $d; done | head -1)
if [ -n "$P" ]; then n0=$(dmesg | grep -c "USB disconnect"); echo "USB camera at $P, drops since this start: $n0 - reading its picture for 150 s"
  timeout 150 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/cam2 -t 140 -c copy -f null - 2>&1 | tail -2 | cut -c1-120
  n1=$(dmesg | grep -c "USB disconnect"); echo "drops while the picture was read (150 s): $(( n1-n0 ))"
  journalctl -u fpv-mediamtx --since "-160s" --no-pager | grep -c "\[usbcam\]" | sed 's/^/camera program starts in that time (1 is right): /'
else echo "USB camera is not plugged in"; fi
echo "[100%] done"
