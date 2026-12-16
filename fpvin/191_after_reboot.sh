#timeout 260
uptime -s; uptime | cut -c1-60; free -m | sed -n 2p
echo "running services: $(systemctl list-units --type=service --state=running --no-legend | wc -l): $(systemctl list-units --type=service --state=running --no-legend | awk '{print $1}' | tr '\n' ' ')"
echo "processes of user1: $(ps -u user1 --no-headers 2>/dev/null | wc -l); desktop helpers: $(ps -eo args | grep -c -E '^/usr/bin/(pipewire|wireplumber)')"
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote NetworkManager tailscaled ssh avahi-daemon | tr '\n' ' '; echo
systemctl --failed --no-legend | head -5; curl -s -m 5 -o /dev/null -w "cockpit -> %{http_code}\n" http://localhost:8080/; tailscale ip -4 | head -1
timeout 20 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1 | sed 's/^/main camera: /'
P=$(for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came" $d/product && basename $d; done | head -1)
if [ -n "$P" ]; then n0=$(dmesg | grep -c "USB disconnect"); echo "USB camera at $P, drops since this start: $n0 - watching 180 s"; sleep 180; n1=$(dmesg | grep -c "USB disconnect")
  echo "drops in 180 s: $(( n1-n0 ))   camera in use: $(pgrep -f 'v4l2src device' >/dev/null && echo yes || echo no)"
  journalctl -u fpv-mediamtx --since "-185s" --no-pager | grep -c "\[usbcam\]" | sed 's/^/camera program starts in that time: /'
else echo "USB camera is not plugged in"; fi
echo "[100%] done"
