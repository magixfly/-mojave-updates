#timeout 280
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.51.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "cam2_brightness_pct" $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt; cp $C /tmp/cfg.keep; D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1)
ap() { python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 6; }
rd() { timeout 20 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam2 2>&1 | tail -1; }
vals() { v4l2-ctl -d $D -C brightness,contrast,saturation,sharpness,gamma,backlight_compensation 2>&1 | tr '\n' ' '; }
systemctl restart fpv-bridge fpv-stickpage
if [ -n "$D" ]; then
  n0=$(dmesg | grep -c "USB disconnect")
  ap; echo "1) all at -1 (camera default): stream $(rd) | $(vals)"
  printf 'cam2_brightness_pct = 25\ncam2_contrast_pct = 60\ncam2_saturation_pct = 40\ncam2_sharpness_pct = 100\ncam2_gamma_pct = 50\ncam2_backlight = 1\n' >> $C
  ap; echo "2) 25/60/40/100/50/on:          stream $(rd) | $(vals)"
  grep -o "cam2 auto .*" /etc/fpv/mediamtx.yml
  cp /tmp/cfg.keep $C; ap; echo "3) back to your settings:       stream $(rd) | $(vals)"
  echo "camera drops during the test: $(( $(dmesg | grep -c 'USB disconnect') - n0 ))"
else ap; echo "no USB camera plugged in - settings installed but not tried on a real camera"; fi
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
systemd-run --on-active=20 --unit=fpv-remote-restart-197 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
