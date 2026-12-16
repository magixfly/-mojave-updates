#timeout 280
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.50.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "cam2_hflip" $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
echo "[20%] install"
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 10
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "USB cameras: $(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null)"; grep -E "^cam2_" /boot/firmware/fpv-config.txt | cut -c1-40
grep -n "usbcam.sh" -A1 /etc/fpv/mediamtx.yml | cut -c1-200
gst-inspect-1.0 videoflip >/dev/null 2>&1 && echo "videoflip: available" || echo "videoflip: MISSING"
D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1)
if [ -n "$D" ]; then
  echo "[50%] test every flip on the real camera (path camtest, 8 s each)"
  for fl in none h v hv; do
    timeout 14 /bin/bash /opt/fpv/usbcam.sh $D 1280 720 30 1500 camtest hw $fl > /tmp/ut.log 2>&1 &
    sleep 7; R=$(timeout 6 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 rtsp://127.0.0.1:8554/camtest 2>&1 | tail -1)
    wait; echo "flip $fl -> ${R:-no stream}   $(grep -c -i "error\|does no work" /tmp/ut.log) errors"; grep -i -m2 "error\|does no work" /tmp/ut.log | cut -c1-160
  done
  rm -f /run/fpv-usbcam-camtest.ffmpeg
else echo "no USB camera plugged in - the flip could not be tried on a real picture"; fi
grep -n "^  all_others\|^  camtest\|~\^" /etc/fpv/mediamtx.yml | head -3
systemd-run --on-active=20 --unit=fpv-remote-restart-178 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
