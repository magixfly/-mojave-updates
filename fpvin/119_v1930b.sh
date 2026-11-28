#timeout 240
B=/var/lib/fpv-backup-v1929; rm -rf $B; mkdir -p $B && cp -a /opt/fpv/. $B/opt; rm -f $B/opt/mediamtx && cp -a /etc/fpv/mediamtx.yml $B/ && cp -a /boot/firmware/fpv-config.txt $B/
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.30.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T 2>/dev/null
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt
echo "--- before: $(grep -E '^video_(idr_period|bitrate_kbps|fps|width|height)' $C | tr '\n' ' ')"
if grep -q '^video_idr_period' $C; then sed -i 's/^video_idr_period.*/video_idr_period = 120/' $C; else echo "video_idr_period = 120" >> $C; fi
echo "--- after:  $(grep -E '^video_idr_period' $C)"
python3 /opt/fpv/apply_config.py 2>&1 | grep -v "not created" | tail -2
grep -E "rpiCameraIDRPeriod" /etc/fpv/mediamtx.yml
systemctl restart fpv-mediamtx fpv-bridge; sleep 12
N=$(timeout 20 ffprobe -v error -rtsp_transport tcp -select_streams v -count_packets -read_intervals "%+10" -show_entries stream=nb_read_packets -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>/dev/null)
echo "frames in 10 s (counted from the first full picture): $N"
if [ -z "$N" ] || [ "$N" -lt 300 ]; then
  echo "!!! video not ok - going back"; cp -a $B/opt/. /opt/fpv/ && cp -a $B/mediamtx.yml /etc/fpv/ && cp -a $B/fpv-config.txt $C && systemctl restart fpv-mediamtx fpv-bridge; sleep 8
fi
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage
curl -s -m 5 -o /dev/null -w "cockpit: http %{http_code}\n" http://localhost:8080/
sleep 8; echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"),d.get("band"))')"
systemd-run --on-active=20 --unit=fpv-remote-restart-119 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
