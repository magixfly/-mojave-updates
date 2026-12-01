#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.40.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q video_saturation_pct $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
echo "[40%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt
set_v() { if grep -q "^$1\b" $C; then sed -i "s/^$1\b.*/$1 = $2/" $C; else echo "$1 = $2" >> $C; fi; }
set_v video_contrast_pct 100; set_v video_saturation_pct 80; set_v video_sharpness_pct 60
sync; python3 /opt/fpv/apply_config.py | head -1
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 12
grep -E "^video_" $C | cut -c1-40
grep "rpiCamera" /etc/fpv/mediamtx.yml | tail -6
journalctl -u fpv-mediamtx --since "-25s" --no-pager | grep -E " ERR " | tail -3
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1
grep -m1 VERSION /opt/fpv/fpvcfg.py
systemd-run --on-active=20 --unit=fpv-remote-restart-162 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
