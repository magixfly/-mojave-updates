#timeout 60
echo "--- everything the system logged in 12 s around three drops (not only the kernel) ---"
journalctl --since "13:28:56" --until "13:29:10" --no-pager -o short-precise | grep -v "is reading from path\|session" | cut -c8-200 | head -60
echo "--- services that react to USB devices ---"
systemctl is-active ModemManager usbmuxd wireplumber pipewire 2>&1 | paste -sd' '
ps -eo user,pid,args | grep -E -i "modem|usbmux|wireplumber|pipewire|modeswitch|libcamera|rpicam|cheese|v4l2" | grep -v grep | cut -c1-130
ls /etc/udev/rules.d/ /usr/lib/udev/rules.d/ 2>/dev/null | grep -i -E "modeswitch|usbmux|fpv|uvc|v4l|webcam"
grep -ril "1bcf" /usr/share/usb_modeswitch 2>/dev/null | head; tar -tzf /usr/share/usb_modeswitch/configPack.tar.gz 2>/dev/null | grep -i "^1bcf" | head
echo "[100%] done"
