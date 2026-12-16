#timeout 90
uptime; vcgencmd get_throttled
echo "--- USB / camera messages of the kernel ---"
dmesg -T | grep -i -E "usb [0-9-]+|uvc|disconnect|reset|over-current|under-voltage|xhci" | tail -25
echo "--- usbcam log (last 40) ---"
journalctl -u fpv-mediamtx --since "-40min" --no-pager | grep -E "usbcam|cam2|runOnDemand|ERR|WAR" | tail -40 | cut -c1-200
echo "--- now ---"
ls -la /run/fpv-usbcam-*.ffmpeg 2>/dev/null; ls /dev/v4l/by-id/ 2>/dev/null
ps -eo pid,etimes,pcpu,args | grep -E "gst-launch|ffmpeg|usbcam" | grep -v grep | cut -c1-170
grep -E "^cam2_" /boot/firmware/fpv-config.txt | cut -c1-40 | tr '\n' ';'; echo
grep -c "" /etc/fpv/mediamtx.yml; systemctl show fpv-mediamtx -p KillMode -p ActiveEnterTimestamp
lsusb -t 2>/dev/null | head -12
echo "[100%] done"
