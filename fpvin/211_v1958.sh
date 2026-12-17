#timeout 240
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.58.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'def usb_cam_slots' $T/pi/apply_config.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; grep -m1 VERSION /opt/fpv/fpvcfg.py
# the camera that was there first stays Cam USB1
python3 - <<'P'
import glob, json, os
c = sorted(glob.glob("/dev/v4l/by-id/usb-*-video-index0"), key=lambda d: (0 if "Hy_RGB" in d else 1, d))
os.makedirs("/var/lib/fpv", exist_ok=True); json.dump((c + [None, None])[:2], open("/var/lib/fpv/usbcams.json", "w")); print("places:", [os.path.basename(x)[4:28] if x else None for x in (c + [None, None])[:2]])
P
ls /run/fpv-usbcam-*.ffmpeg 2>/dev/null | tr '\n' ' '; echo "(slow-way notes before)"
python3 /opt/fpv/apply_config.py 2>&1 | grep -i "usb\|small\|sound" | cut -c1-150
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 10
cnt() { dmesg | grep -c "USB disconnect"; }
rd() { timeout $(( $2 + 25 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
a=$(cnt); t=$(date +%H:%M:%S)
echo "--- all three cameras at the same time, 40 s ---"
rd cam 40 & rd cam2 40 & rd cam3 40 & wait
for p in cam cam2 cam3; do echo "$p: $(cat /tmp/rd_$p) $(timeout 12 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=width,height -of csv=p=0 rtsp://127.0.0.1:8554/$p 2>&1 | tail -1)"; done
echo "drops in the test: $(( $(cnt)-a ))  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  load $(cut -d' ' -f1 /proc/loadavg)"
top -bn1 | sed -n 8,11p | cut -c48-100
journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -o "\[usbcam\].*" | cut -c1-125 | sort | uniq -c | head -8
curl -s http://127.0.0.1:8080/api/paths; echo
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '
systemd-run --on-active=20 --unit=fpv-remote-restart-211 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
