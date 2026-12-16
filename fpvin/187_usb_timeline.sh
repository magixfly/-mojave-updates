#timeout 200
uptime; vcgencmd get_throttled; lsusb | cut -c1-90
echo "--- camera drops per minute since the Pi started (minute: count) ---"
dmesg -T | grep "USB disconnect" | awk '{print substr($4,1,5)}' | sort | uniq -c | awk '{printf "%s:%s  ", $2, $1} END{print ""}'
echo "--- last USB lines ---"; dmesg -T | grep -E "usb [0-9]-[0-9.]+:" | tail -6 | cut -c1-110
P=$(for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came" $d/product && basename $d; done | head -1)
if [ -n "$P" ]; then n0=$(dmesg | grep -c "USB disconnect"); sleep 120; n1=$(dmesg | grep -c "USB disconnect"); echo "camera at $P: drops in the last 120 s: $(( n1-n0 ))"; else echo "camera is not plugged in at the Pi right now"; fi
echo "--- what else draws power / is connected ---"
cat /sys/kernel/debug/usb/devices 2>/dev/null | grep -E "MxPwr|Product" | paste - - | cut -c1-120 | head -8
pinctrl get 2,3,4,14,15,17,22,27 2>/dev/null | cut -c1-70
echo "[100%] done"
