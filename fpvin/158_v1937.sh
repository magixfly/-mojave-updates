#timeout 240
echo "[10%] download"
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.37.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q picture_lines $T/pi/apply_config.py || { echo "wrong package"; exit 1; }
echo "[30%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt; cp $C $C.bak
grep -q "^video_tuning" $C || printf 'video_tuning = imx462\nvideo_ev_x10 = 5\n' >> $C
sync
probe() { timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1; }
echo "[50%] apply"
python3 /opt/fpv/apply_config.py 2>&1 | tail -3
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 12
grep -n "rpiCamera" /etc/fpv/mediamtx.yml | tail -4
R=$(probe); echo "stream: $R"
journalctl -u fpv-mediamtx --since "-40s" --no-pager | grep -i -E "ERR|WAR|tuning|ready" | tail -6
if ! echo "$R" | grep -q h264; then
  echo "[70%] no picture with new settings - back to automatic tuning"
  sed -i 's/^video_tuning.*/video_tuning = auto/' $C; python3 /opt/fpv/apply_config.py | tail -1; systemctl restart fpv-mediamtx; sleep 12; echo "stream: $(probe)"
fi
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
systemd-run --on-active=20 --unit=fpv-remote-restart-158 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
