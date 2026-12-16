#timeout 260
uptime -s; lsusb -t 2>/dev/null | grep -E "Video" | head -2
P=$(for d in /sys/bus/usb/devices/*; do [ -f $d/product ] && grep -qi "came" $d/product && basename $d; done | head -1); echo "camera at port: ${P:-not found}  power/control=$(cat /sys/bus/usb/devices/$P/power/control 2>/dev/null)"
cnt() { dmesg | grep -c "$P: USB disconnect"; }
n0=$(cnt); t0=$(date +%s); echo "drops on this port before the watch: $n0"
for i in $(seq 1 18); do sleep 10; n=$(cnt); w=$(pgrep -f "v4l2src device" >/dev/null && echo streaming || echo idle); echo "$(( $(date +%s)-t0 ))s: drops +$(( n-n0 )), camera $w"; done | awk 'NR%4==0 || /\+[1-9]/' | awk '!s[$0]++' | tail -12
echo "drops in 200 s: $(( $(cnt)-n0 ))"
dmesg -T | grep "USB disconnect" | tail -3 | cut -c1-62; grep -E "^cam2_(width|height|hflip|vflip)" /boot/firmware/fpv-config.txt | tr "\n" ";"; echo; vcgencmd get_throttled
echo "[100%] done"
