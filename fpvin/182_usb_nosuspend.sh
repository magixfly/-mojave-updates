#timeout 280
R=/etc/udev/rules.d/99-fpv-usbcam.rules
cat > $R <<'U'
# Mojave FPV: USB cameras must not go to sleep between two starts (cheap cameras drop off the bus on wake-up)
ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{ID_USB_INTERFACES}=="*:0e*", TEST=="power/control", ATTR{power/control}="on"
U
udevadm control --reload; udevadm trigger --action=add --subsystem-match=usb; sleep 2
for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came\|cam\|video\|webcam" $d/product 2>/dev/null && echo "$(basename $d) $(cat $d/product): power/control=$(cat $d/power/control)"; done
n0=$(dmesg | grep -c "1-1.1: USB disconnect"); t0=$(date +%s)
echo "watching 180 s ... (drops so far: $n0)"
for i in $(seq 1 18); do sleep 10; n=$(dmesg | grep -c "1-1.1: USB disconnect"); w=$(pgrep -f "v4l2src device" >/dev/null && echo streaming || echo idle); echo "$(( $(date +%s)-t0 ))s: drops +$(( n-n0 )), camera $w"; done | awk 'NR%3==0 || /\+[1-9]/'
dmesg -T | grep -E "1-1.1: USB disconnect" | tail -4 | cut -c1-60
journalctl -u fpv-mediamtx --since "-190s" --no-pager | grep -E "\[usbcam\]|path destroyed" | cut -c1-16,40-150 | tail -8
cat /sys/bus/usb/devices/1-1.1/power/control; vcgencmd get_throttled
echo "[100%] done"
