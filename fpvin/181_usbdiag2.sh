#timeout 200
echo "--- every camera drop since start of the Pi (kernel) ---"
dmesg -T | grep -E "USB disconnect|new high-speed USB device" | grep "1-1.1" | cut -c1-80
echo "--- camera starts / settings applied (mediamtx) ---"
journalctl -u fpv-mediamtx -b --no-pager | grep -E "\[usbcam\]|path destroyed|Started|unplugged|still in use" | cut -c1-16,40-175 | tail -30
echo "--- camera power data ---"
S=/sys/bus/usb/devices/1-1.1; cat $S/power/control $S/power/autosuspend_delay_ms $S/bMaxPower $S/speed 2>/dev/null | tr '\n' ' '; echo
lsusb -v -d 1bcf:2ced 2>/dev/null | grep -E "MaxPower|bcdUSB|iProduct" | head -4
v4l2-ctl -d /dev/v4l/by-id/usb-*-video-index0 --list-formats-ext 2>/dev/null | grep -E "\[|Size|Interval" | head -30 | tr -s ' ' | paste -sd' ' | cut -c1-600
echo "--- steady test: 60 s reading 1280x720 MJPEG straight from the camera, nothing else changes ---"
if pgrep -f "v4l2src device" >/dev/null; then echo "somebody is watching the USB camera right now - steady test skipped (close the cockpit and run again)"; else
  n0=$(dmesg | grep -c "1-1.1: USB disconnect"); D=$(ls /dev/v4l/by-id/usb-*-video-index0 | head -1)
  timeout 70 v4l2-ctl -d $D --set-fmt-video=width=1280,height=720,pixelformat=MJPG --set-parm=30 --stream-mmap --stream-count=1800 --stream-to=/dev/null 2>&1 | tr -d '<' | tail -c 120; echo
  n1=$(dmesg | grep -c "1-1.1: USB disconnect"); echo "drops during the steady test: $(( n1 - n0 ))"
fi
echo "[100%] done"
