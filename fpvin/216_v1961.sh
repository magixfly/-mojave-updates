#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.61.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'fpv-usbcam-try.lock' $T/pi/usbcam.sh || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; grep -m1 VERSION /opt/fpv/fpvcfg.py
rm -f /run/fpv-usbcam-hw-*; systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 10
cnt() { dmesg | grep -c "USB disconnect"; }
rd() { timeout $(( $2 + 30 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
a=$(cnt); t=$(date +%H:%M:%S)
echo "--- all three cameras at the same time, 40 s ---"
rd cam 40 & rd cam2 40 & rd cam3 40 & wait
for p in cam cam2 cam3; do echo "$p: $(cat /tmp/rd_$p)"; done
y=$(timeout 25 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/cam3 -frames:v 10 -vf signalstats,metadata=print:file=- -f null - 2>/dev/null | grep -o "YAVG=[0-9.]*" | tail -1); echo "cam3 picture brightness (0 = black): $y"
echo "drops in the test: $(( $(cnt)-a ))  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  load $(cut -d' ' -f1 /proc/loadavg)"
top -bn1 | sed -n 8,11p | cut -c48-100
journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -o "\[usbcam\].*" | cut -c1-135 | sort | uniq -c | head -8
sleep 12; rd cam3s 12; echo "cam3 small alone: $(cat /tmp/rd_cam3s)"
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '
systemd-run --on-active=20 --unit=fpv-remote-restart-216 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
