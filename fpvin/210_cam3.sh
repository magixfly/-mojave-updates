#timeout 150
echo "== USB cameras"; ls /dev/v4l/by-id/ 2>&1 | grep index0
lsusb | grep -vi "hub" | cut -c1-90
echo "== paths before: $(grep -oE '^  (cam[0-9]*s?|mic):' /etc/fpv/mediamtx.yml | tr -d ' \n')"
python3 /opt/fpv/apply_config.py 2>&1 | tail -4 | cut -c1-160; systemctl restart fpv-mediamtx; sleep 10
echo "== paths after:  $(grep -oE '^  (cam[0-9]*s?|mic):' /etc/fpv/mediamtx.yml | tr -d ' \n')"
grep -o "usbcam.sh .*" /etc/fpv/mediamtx.yml | cut -c1-170
for D in /dev/v4l/by-id/usb-*-video-index0; do echo "-- $D"; v4l2-ctl -d $D --list-formats-ext 2>/dev/null | grep -E "^\s+\[|Size" | awk '/\[/{f=$0} /Size/{print f" "$3}' | grep -E "1920x1080|1280x720|640x480" | tr -s ' ' | tr '\n' ';'; echo; done
arecord -l 2>&1 | grep "^card" | cut -c1-90
for p in cam2 cam3 cam3s; do
  fr=$(timeout 30 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$p -t 8 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1)
  sz=$(timeout 15 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=width,height -of csv=p=0 rtsp://127.0.0.1:8554/$p 2>&1 | tail -1)
  echo "$p 8 s: ${fr:-no picture} $sz"
done
journalctl -u fpv-mediamtx --since "-70s" --no-pager | grep -o "\[usbcam\].*" | cut -c1-120 | sort | uniq -c | head -8
echo "drops since start: $(dmesg | grep -c 'USB disconnect')  $(dmesg | grep -ci 'over-current')x over-current  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  load $(cut -d' ' -f1 /proc/loadavg)"
echo "[100%] done"
