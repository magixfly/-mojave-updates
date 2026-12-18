#timeout 150
echo "== cameras"; ls /dev/v4l/by-id/ 2>&1 | grep index0; cat /var/lib/fpv/usbcams.json 2>/dev/null; echo
echo "paths: $(curl -s http://127.0.0.1:8080/api/paths)"
echo "== network"; ip -4 -o addr | awk '{print $2, $4}' | tr '\n' ';'; echo; ip route | grep default | cut -c1-80
tailscale status 2>&1 | head -6 | cut -c1-110
grep -nE "webrtc(AdditionalHosts|ICEServers|LocalUDPAddress|IPsFromInterfaces|IPsFromInterfacesList|Address)" -A3 /etc/fpv/mediamtx.yml | cut -c1-120 | head -24
rd() { timeout $(( $2 + 30 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
t=$(date +%H:%M:%S); rd cam 10 & rd cam2 10 & rd cam3 10 & wait
for p in cam cam2 cam3; do echo "$p 10 s: $(cat /tmp/rd_$p)"; done
echo "== WHEP over the Tailscale address"
TS=$(tailscale ip -4 2>/dev/null | head -1)
for p in cam cam2 cam3; do echo "$p: $(curl -s -o /dev/null -w '%{http_code}' -m 8 -X OPTIONS http://$TS:8889/$p/whep)"; done
journalctl -u fpv-mediamtx --since "-15min" --no-pager | grep -iE "usbcam|WRN|ERR|closed|deadline|ICE" | sed 's/.*mediamtx\[[0-9]*\]: //' | cut -c1-170 | sed -E 's/[0-9a-f]{8}\]/X]/; s/[0-9]{4}\/[0-9/]+ [0-9:]+ //' | sort | uniq -c | sort -rn | head -14
echo "drops: $(dmesg | grep -c 'USB disconnect')  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  up $(uptime -p)"
echo "[100%] done"
