#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.59.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'id="selmain"' $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; grep -m1 VERSION /opt/fpv/fpvcfg.py
echo "--- LifeCam tests (video server stopped for about 40 s)"
systemctl stop fpv-mediamtx; sleep 3; pkill -f usbcam.sh; pkill gst-launch-1.0; sleep 1
D=$(ls /dev/v4l/by-id/usb-Microsoft*index0)
t() { local n=$1; shift; s=$(date +%s.%N); timeout 12 gst-launch-1.0 -q "$@" >/tmp/g.out 2>&1; r=$?; echo "$n: exit $r after $(echo "$(date +%s.%N) - $s" | bc | cut -c1-4) s  $(grep -i "error\|warn" /tmp/g.out | head -2 | cut -c1-150 | tr '\n' ' ')"; }
S="v4l2src device=$D num-buffers=45 ! image/jpeg,width=1280,height=720,framerate=30/1"
t "A camera only          " $S ! fakesink
t "B video-chip decode    " $S ! v4l2jpegdec ! video/x-raw,format=I420 ! fakesink
t "C software decode      " $S ! jpegdec ! videoconvert ! video/x-raw,format=I420 ! fakesink
t "D software + chip coder" $S ! jpegdec ! videoconvert ! video/x-raw,format=I420 ! v4l2h264enc ! 'video/x-h264,level=(string)4.2' ! fakesink
t "E chip decode + coder  " $S ! v4l2jpegdec ! video/x-raw,format=I420 ! v4l2h264enc ! 'video/x-h264,level=(string)4.2' ! filesink location=/tmp/e.h264
ls -l /tmp/e.h264 2>/dev/null | awk '{print "E wrote", $5, "bytes"}'; rm -f /tmp/e.h264
timeout 8 gst-launch-1.0 -q v4l2src device=$D num-buffers=1 ! image/jpeg,width=1280,height=720 ! filesink location=/tmp/one.jpg 2>/dev/null; file /tmp/one.jpg | cut -c1-200
systemctl start fpv-mediamtx; sleep 4; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '
systemd-run --on-active=20 --unit=fpv-remote-restart-213 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
