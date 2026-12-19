#timeout 150
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.67.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'udpMaxPayloadSize: 1180' $T/pi/apply_config.py || { echo "wrong package"; exit 1; }
echo "== packet sizes before (RTP over RTSP, 4 s each)"
sz() { timeout 12 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t 4 -c copy -f rtp -payload_type 96 "rtp://127.0.0.1:5$2?pkt_size=65000" >/dev/null 2>&1 & 
  timeout 9 tcpdump -i lo -nn -q "tcp src port 8554" -c 4000 2>/dev/null | grep -oE "tcp [0-9]+" | awk '{print $2}' | sort -n | tail -1; wait; }
which tcpdump >/dev/null 2>&1 || echo "(no tcpdump)"
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; grep -n "udpMaxPayloadSize" /etc/fpv/mediamtx.yml
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 9; grep -m1 VERSION /opt/fpv/fpvcfg.py
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
rd() { timeout $(( $2 + 25 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
t=$(date +%H:%M:%S); rd cam 8 & rd cam2 8 & rd cam3 8 & wait; for p in cam cam2 cam3; do echo "$p 8 s: $(cat /tmp/rd_$p)"; done
sleep 25
journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -iE "too big|remux|WRN|ERR" | sed 's/.*mediamtx\[[0-9]*\]: //' | sed -E 's/[0-9]{4}\/[0-9/]+ [0-9:]+ //; s/session [0-9a-f]+/session X/' | sort | uniq -c | head -6 | cut -c1-170
echo "== iPhone sessions after the change"; journalctl -u fpv-mediamtx --since "$t" --no-pager -o short | grep -E "WebRTC" | sed -E 's/^[A-Za-z]+ [0-9]+ ([0-9:]+) .*\[session ([0-9a-f]{4})[0-9a-f]*\] /\1 \2 /; s/local candidate.*//; s/created by /from /' | cut -c1-90 | tail -14
systemd-run --on-active=20 --unit=fpv-remote-restart-228 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
