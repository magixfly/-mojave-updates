#timeout 90
C=/boot/firmware/fpv-config.txt; D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1)
echo "before: $(grep -E '^cam2_(brightness|contrast|saturation|sharpness|gamma)_pct|^cam2_backlight' $C | tr '\n' ';')"
sed -i -E '/^cam2_(brightness|contrast|saturation|sharpness|gamma)_pct\b/d; /^cam2_backlight\b/d' $C; sync
echo "after:  $(grep -c -E '^cam2_(brightness|contrast|saturation|sharpness|gamma)_pct|^cam2_backlight' $C) such lines left (0 = camera defaults)"
grep -E "^cam2_|^video_(width|height|fps|ev)" $C | cut -c1-36 | tr '\n' ';'; echo
python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 6
grep -o "cam2 auto .*" /etc/fpv/mediamtx.yml
timeout 20 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam2 2>&1 | tail -1
[ -n "$D" ] && v4l2-ctl -d $D -C brightness,contrast,saturation,sharpness,gamma,backlight_compensation 2>&1 | tr '\n' ' '; echo
echo "camera drops since start: $(dmesg | grep -c 'USB disconnect')  (start $(uptime -s))"
echo "[100%] done"
