#timeout 120
D=$(readlink -f /dev/v4l/by-id/usb-*-video-index0 | head -1); echo "camera device: $D"
echo "--- processes that hold it ---"
for p in /proc/[0-9]*; do ls -l $p/fd 2>/dev/null | grep -q " $D$" && echo "$(basename $p) age=$(ps -o etimes= -p $(basename $p))s ppid=$(ps -o ppid= -p $(basename $p)) parent=$(ps -o comm= -p $(ps -o ppid= -p $(basename $p))) : $(tr '\0' ' ' < $p/cmdline | cut -c1-150)"; done
echo "--- all camera related processes ---"
ps -eo pid,ppid,etimes,pcpu,args | grep -E "gst-launch|ffmpeg|usbcam|v4l2" | grep -v grep | cut -c1-170
echo "--- drops today, per hour ---"; dmesg -T | grep "USB disconnect" | awk '{print substr($4,1,2)":00"}' | sort | uniq -c | tr '\n' ' '; echo
dmesg -T | grep "USB disconnect" | head -3 | cut -c1-70
echo "--- heat ---"; vcgencmd measure_temp; vcgencmd get_throttled
echo "--- when did cam2 last deliver a picture / first 'still in use' ---"
journalctl -u fpv-mediamtx -b --no-pager | grep -E "\[usbcam\] cam2s?:" | grep -v "still in use" | tail -4 | cut -c1-16,40-170
journalctl -u fpv-mediamtx -b --no-pager | grep -c "still in use" | sed 's/^/"still in use" lines today: /'
journalctl -u fpv-mediamtx -b --no-pager | grep "still in use" | head -1 | cut -c1-16
echo "[100%] done"
