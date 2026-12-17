#timeout 200
rd() { timeout $(( $2 + 25 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
j() { journalctl -u fpv-mediamtx --since "$1" --no-pager | grep -i "usbcam\|gst\|error\|cam3" | sed 's/.*mediamtx\[[0-9]*\]: //' | cut -c1-200 | sort | uniq -c | sort -rn | head -10; }
sleep 12
t=$(date +%H:%M:%S); echo "--- cam3 alone 15 s"; rd cam3 15; echo "cam3: $(cat /tmp/rd_cam3)"; j $t; ls /run/fpv-usbcam-* 2>/dev/null
sleep 12; t=$(date +%H:%M:%S); echo "--- cam3 small alone 15 s"; rd cam3s 15; echo "cam3s: $(cat /tmp/rd_cam3s)"; j $t
sleep 12; t=$(date +%H:%M:%S); echo "--- cam2 + cam3 20 s"; rd cam2 20 & rd cam3 20 & wait; echo "cam2: $(cat /tmp/rd_cam2)  cam3: $(cat /tmp/rd_cam3)"; j $t
D=$(ls /dev/v4l/by-id/usb-Microsoft*index0); echo "--- direct read of the LifeCam, 1280x720 MJPG, 5 s"
sleep 12; timeout 12 v4l2-ctl -d "$D" --set-fmt-video=width=1280,height=720,pixelformat=MJPG --stream-mmap --stream-count=100 --stream-to=/dev/null 2>&1 | tr '\r' '\n' | tail -2 | cut -c1-120
lsusb -t | cut -c1-90
dmesg | tail -6 | cut -c1-140
echo "temp $(vcgencmd measure_temp)"
echo "[100%] done"
