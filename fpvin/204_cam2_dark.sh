#timeout 120
C=/boot/firmware/fpv-config.txt; D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1)
echo "== config"; grep -E "^cam2_|^video_(ev|metering|contrast|brightness|saturation|sharpness|denoise|tuning|wide|width|height|fps)" $C | cut -c1-40 | tr '\n' ';'; echo
echo "config changed: $(stat -c %y $C | cut -c1-19)"
echo "== camera $D"; v4l2-ctl -d $D --list-ctrls 2>&1 | cut -c1-140
echo "== running"; grep -o "cam2 auto .*" /etc/fpv/mediamtx.yml; pgrep -af "gst-launch|ffmpeg" | cut -c1-260
echo "== brightness of the pictures (0-255)"
for p in cam cam2; do
  y=$(timeout 25 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$p -frames:v 20 -vf signalstats,metadata=print:file=- -f null - 2>/dev/null | grep -o "YAVG=[0-9.]*" | tail -5 | tr '\n' ' ')
  echo "$p: $y"
done
echo "drops since start: $(dmesg | grep -c 'USB disconnect')  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)"
echo "[100%] done"
