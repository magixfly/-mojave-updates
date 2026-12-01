#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.42.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "idrSync" $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
echo "[40%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt
FPS=$(sed -n 's/^video_fps *= *\([0-9]*\).*/\1/p' $C)
sed -i "s/^video_idr_period\( *\)= *[0-9]*/video_idr_period\1= $FPS/" $C
sync; python3 /opt/fpv/apply_config.py >/dev/null 2>&1
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 12
grep -E "^video_(width|height|fps|idr)" $C | cut -c1-34; grep -E "IDR|FPS" /etc/fpv/mediamtx.yml
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1
grep -m1 VERSION /opt/fpv/fpvcfg.py
systemd-run --on-active=20 --unit=fpv-remote-restart-164 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
