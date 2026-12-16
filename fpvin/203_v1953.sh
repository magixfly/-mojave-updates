#timeout 560
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.53.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "left-over camera program" $T/pi/usbcam.sh || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; grep -m1 VERSION /opt/fpv/fpvcfg.py
echo "left-over before: $(pgrep -f 'bash /opt/fpv/usbcam.sh' | wc -l) usbcam, $(pgrep -f 'gst-launch' | wc -l) gst"
cnt() { dmesg | grep -c "USB disconnect"; }
rd() { # path seconds
  a=$(cnt); t=$(date +%H:%M:%S)
  fr=$(timeout $(( $2 + 25 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1)
  echo "$1 for $2 s: ${fr:-no picture}, camera drops $(( $(cnt)-a )), temp $(vcgencmd measure_temp | cut -d= -f2), CPU load $(cut -d' ' -f1 /proc/loadavg)"
  journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -o "\[usbcam\].*" | cut -c1-110 | sort | uniq -c | head -6; }
rd cam2 20
echo "left-over after the first start: $(pgrep -f 'bash /opt/fpv/usbcam.sh' | wc -l) usbcam (2 = one running + its watcher is fine), $(pgrep -f 'gst-launch' | wc -l) gst"
sleep 14
echo "--- A) big picture 1920x1080 (software) 200 s ---"; rd cam2 200; sleep 14
echo "--- B) small picture 640x480 (video chip) 200 s ---"; rd cam2s 200
vcgencmd get_throttled; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '
systemd-run --on-active=20 --unit=fpv-remote-restart-203 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
