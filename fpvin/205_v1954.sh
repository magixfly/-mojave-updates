#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.54.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'id="pipbtns"' $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; grep -m1 VERSION /opt/fpv/fpvcfg.py
C=/boot/firmware/fpv-config.txt; D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1)
echo "before: $(grep -E '^cam2_brightness_pct' $C)"
sed -i -E 's/^(cam2_brightness_pct\s*=\s*)-?[0-9]+/\1-1/' $C; sync
echo "after:  $(grep -E '^cam2_brightness_pct' $C)"
python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 8
grep -o "cam2 auto .*" /etc/fpv/mediamtx.yml
for p in cam cam2; do
  y=$(timeout 25 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$p -frames:v 20 -vf signalstats,metadata=print:file=- -f null - 2>/dev/null | grep -o "YAVG=[0-9.]*" | tail -1)
  echo "$p brightness: $y"
done
v4l2-ctl -d $D -C brightness 2>&1
curl -s http://127.0.0.1:8080/ | grep -c 'id="pipbtns"'
echo "temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  load $(cut -d' ' -f1-3 /proc/loadavg)"; top -bn1 | sed -n 7,12p | cut -c1-100
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '
systemd-run --on-active=20 --unit=fpv-remote-restart-205 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
