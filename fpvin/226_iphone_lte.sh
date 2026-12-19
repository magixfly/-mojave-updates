#timeout 120
echo "== tailscale"; tailscale status 2>&1 | grep -E "iphone|nbl|mojave" | cut -c1-120
tailscale ping -c 2 --timeout 4s iphone-xii 2>&1 | tail -2 | cut -c1-110
echo "paths: $(curl -s -m 5 http://127.0.0.1:8080/api/paths)"
systemctl is-active fpv-mediamtx fpv-bridge tailscaled | tr '\n' ' '; echo
echo "== cameras"; ls /dev/v4l/by-id/ 2>&1 | grep index0; rpicam-hello --list-cameras 2>&1 | grep -m2 -iE "imx|No cameras"
rd() { timeout $(( $2 + 25 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
rd cam 8 & rd cam2 8 & rd cam3 8 & wait; for p in cam cam2 cam3; do echo "$p 8 s: $(cat /tmp/rd_$p)"; done
echo "== requests from the iPhone (100.76.27.53) in the last 30 min"
journalctl -u fpv-mediamtx --since "-30min" --no-pager | grep -E "WebRTC" | sed 's/.*mediamtx\[[0-9]*\]: //' | sed -E 's/[0-9]{4}\/[0-9/]+ [0-9:]+ //; s/session [0-9a-f]+/session X/' | sort | uniq -c | sort -rn | head -10 | cut -c1-170
journalctl -u fpv-bridge --since "-30min" --no-pager | grep -c "100.76.27.53" | sed 's/^/bridge log lines with the iPhone: /'
ss -tn state established 2>/dev/null | grep -c "100.76.27.53" | sed 's/^/open TCP connections from the iPhone now: /'
grep -nE "^webrtc" /etc/fpv/mediamtx.yml | cut -c1-110
echo "drops: $(dmesg | grep -c 'USB disconnect')  temp $(vcgencmd measure_temp) $(vcgencmd get_throttled)"
echo "[100%] done"
