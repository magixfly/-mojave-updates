#timeout 280
C=/boot/firmware/fpv-config.txt; cp $C /tmp/cfg.keep
setf() { for k in cam2_hflip cam2_vflip; do sed -i "/^$k\b/d" $C; done; printf 'cam2_hflip = %s\ncam2_vflip = %s\n' $1 $2 >> $C; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 6; }
probe() { timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate -of csv=p=0 rtsp://127.0.0.1:8554/$1 2>&1 | tail -1; }
ls /run/fpv-usbcam-*.ffmpeg 2>/dev/null && echo "(fallback marker existed before the test)"
for f in "0 0" "1 0" "0 1" "1 1"; do
  setf $f; t=$(date +%H:%M:%S)
  echo "== hflip/vflip $f : $(grep -o 'cam2 auto [a-z]*' /etc/fpv/mediamtx.yml)"
  echo "   big   (1080p): $(probe cam2)";  cpu=$(top -bn1 | grep -m1 gst-launch | awk '{print $9}'); echo "   CPU of the converter: ${cpu:-?} %"
  sleep 12
  echo "   small (480p) : $(probe cam2s)"
  journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -o "\[usbcam\].*" | sort | uniq -c | cut -c1-150
  ls /run/fpv-usbcam-*.ffmpeg 2>/dev/null | sed 's/^/   FALLBACK MARKER: /'
  sleep 11
done
cp /tmp/cfg.keep $C; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 6
echo "restored: $(grep -o 'cam2 auto [a-z]*' /etc/fpv/mediamtx.yml); main camera: $(probe cam)"
systemctl is-active fpv-mediamtx fpv-bridge | tr '\n' ' '
echo "[100%] done"
