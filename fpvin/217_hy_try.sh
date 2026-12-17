#timeout 90
systemctl stop fpv-mediamtx; sleep 3; pkill -f usbcam.sh; pkill gst-launch-1.0; sleep 1
D=$(ls /dev/v4l/by-id/usb-SBJS*index0)
t() { local n=$1; shift; s=$(date +%s.%N); timeout 9 gst-launch-1.0 -q "$@" >/tmp/g.out 2>&1; r=$?; echo "$n: exit $r after $(echo "$(date +%s.%N) - $s" | bc | cut -c1-4) s  $(grep -i "error\|warn\|not-neg" /tmp/g.out | head -2 | cut -c1-170 | tr '\n' ' ')"; }
S="v4l2src device=$D num-buffers=20 ! image/jpeg,width=1280,height=720,framerate=30/1"
t "A camera only    " $S ! fakesink
t "B chip decode    " $S ! v4l2jpegdec ! video/x-raw,format=I420 ! fakesink
t "C chip dec+coder " $S ! v4l2jpegdec ! video/x-raw,format=I420 ! v4l2h264enc ! 'video/x-h264,level=(string)4.2' ! fakesink
t "D chip dec, 60buf" v4l2src device=$D num-buffers=60 ! image/jpeg,width=1280,height=720,framerate=30/1 ! v4l2jpegdec ! video/x-raw,format=I420 ! v4l2h264enc ! 'video/x-h264,level=(string)4.2' ! fakesink
rm -f /run/fpv-usbcam-hw-*; systemctl start fpv-mediamtx; sleep 3; systemctl is-active fpv-mediamtx
echo "[100%] done"
