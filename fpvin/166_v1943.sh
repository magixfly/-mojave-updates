#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.43.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "video_wide" $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
echo "[40%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt
H=$(sed -n 's/^video_height *= *\([0-9]*\).*/\1/p' $C)
grep -q "^video_wide" $C || echo "video_wide = 1" >> $C
if [ "$H" -lt 1080 ]; then sed -i "s/^video_fps\( *\)= *[0-9]*/video_fps\1= 30/; s/^video_idr_period\( *\)= *[0-9]*/video_idr_period\1= 30/" $C; fi
sync; python3 /opt/fpv/apply_config.py >/dev/null 2>&1
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 12
grep -E "^video_(width|height|fps|idr|wide)" $C | cut -c1-34; grep -E "Mode|IDR|FPS" /etc/fpv/mediamtx.yml
journalctl -u fpv-mediamtx --since "-25s" --no-pager | grep -o "Selected sensor format: [^ ]*" | tail -1
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1
grep -m1 VERSION /opt/fpv/fpvcfg.py
systemd-run --on-active=20 --unit=fpv-remote-restart-166 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
