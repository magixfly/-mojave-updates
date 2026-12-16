#timeout 420
D=$(ls /dev/v4l/by-id/usb-*-video-index0 | head -1)
cnt() { dmesg | grep -c "1-1.1: USB disconnect"; }
systemctl stop fpv-mediamtx; sleep 3; pkill -f "v4l2src device" 2>/dev/null; sleep 2
a=$(cnt); sleep 75; b=$(cnt); echo "A) camera plugged in but NOT used, 75 s:            drops $(( b-a ))"
rd() { # w h seconds
  a=$(cnt); D=$(ls /dev/v4l/by-id/usb-*-video-index0 2>/dev/null | head -1); [ -n "$D" ] || { sleep 3; D=$(ls /dev/v4l/by-id/usb-*-video-index0 | head -1); }
  out=$(timeout $3 v4l2-ctl -d $D --set-fmt-video=width=$1,height=$2,pixelformat=MJPG --set-parm=30 --stream-mmap --stream-count=$(( $3*30 )) --stream-to=/dev/null 2>&1 | tr -d '<\n' | tail -c 60)
  b=$(cnt); echo "$4 ${1}x$2 for $3 s: drops $(( b-a ))   [$out]"; sleep 4; }
rd 640 480 60  "B) picture read straight from the camera,"
rd 1280 720 60 "C) picture read straight from the camera,"
rd 1920 1080 60 "D) picture read straight from the camera,"
echo "controls of the camera:"; v4l2-ctl -d $(ls /dev/v4l/by-id/usb-*-video-index0 | head -1) -l 2>/dev/null | cut -c1-110 | head -20
systemctl start fpv-mediamtx; sleep 8; systemctl is-active fpv-mediamtx
echo "[100%] done"
