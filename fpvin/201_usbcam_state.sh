#timeout 120
uptime; vcgencmd get_throttled; lsusb | cut -c1-80
P=$(for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came" $d/product && basename $d; done | head -1)
echo "USB camera: ${P:-NOT FOUND}"
[ -n "$P" ] && echo "standby (power saving) of the camera: control=$(cat /sys/bus/usb/devices/$P/power/control) (on = never sleeps), state=$(cat /sys/bus/usb/devices/$P/power/runtime_status)"
echo "drops since start: $(dmesg | grep -c 'USB disconnect')"; dmesg -T | grep -E "USB disconnect|new high-speed" | tail -6 | cut -c1-80
echo "desktop helpers running: $(ps -eo args | grep -c -E '^/usr/bin/(pipewire|wireplumber)'); processes of user1: $(ps -u user1 --no-headers 2>/dev/null | wc -l)"
ls /dev/v4l/by-id/ 2>/dev/null | tr '\n' ' '; echo
grep -o "cam2 auto .*" /etc/fpv/mediamtx.yml; grep -E "^cam2_(enable|width|height|fps)" /boot/firmware/fpv-config.txt | tr -s ' ' | tr '\n' ';'; echo
echo "--- last camera lines ---"; journalctl -u fpv-mediamtx --since "-30min" --no-pager | grep -E "usbcam|cam2" | tail -12 | cut -c1-16,40-170
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam2 2>&1 | tail -1 | sed 's/^/cam2 now: /'
echo "[100%] done"
