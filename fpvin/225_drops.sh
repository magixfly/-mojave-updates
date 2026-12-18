#timeout 60
echo "== which device drops (kernel log, whole uptime)"
dmesg | grep -E "USB disconnect, device number" | grep -oE "usb [0-9.-]+" | sort | uniq -c
dmesg | grep -E "Product:|Manufacturer:" | sed 's/^\[[ 0-9.]*\] //' | sort | uniq -c | sort -rn | head -8
echo "== per hour"; journalctl -k --since "-20h" --no-pager -o short | grep "USB disconnect" | awk '{print substr($3,1,2)":00"}' | uniq -c | tr '\n' ' '; echo
echo "== other kernel messages"; dmesg | grep -iE "over-current|under-voltage|voltage|reset high-speed|device descriptor read|error -" | sed 's/^\[[ 0-9.]*\] //' | sed -E 's/[0-9]+-[0-9.]+/X/' | sort | uniq -c | sort -rn | head -8
lsusb -t | cut -c1-80
grep -E "^cam2_(width|height|fps|pipeline)|^cam2_pip_(width|height)" /boot/firmware/fpv-config.txt | tr -s ' ' | tr '\n' ';'; echo
echo "temp $(vcgencmd measure_temp) $(vcgencmd get_throttled) load $(cut -d' ' -f1-3 /proc/loadavg)"; top -bn1 | sed -n 8,11p | cut -c48-100
echo "[100%] done"
