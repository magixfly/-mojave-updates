#timeout 60
echo "== usb devices"; lsusb | cut -c1-90; lsusb -t | cut -c1-80
echo "== video devices"; v4l2-ctl --list-devices 2>&1 | head -30
echo "== config"; grep -E "^(cam2|cam3|main_cam|pip|view|cam_)[a-z0-9_]* *=" /boot/firmware/fpv-config.txt | tr -s ' ' | tr '\n' ';' | cut -c1-900; echo
echo "== mediamtx paths"; curl -s -m 5 http://127.0.0.1:9997/v3/paths/list | python3 -c 'import sys,json
for p in json.load(sys.stdin).get("items",[]): print(p.get("name"), "ready" if p.get("ready") else "NOT ready", "readers", len(p.get("readers",[])))' 2>&1
echo "== services"; systemctl list-units 'fpv-*' --no-pager --plain --no-legend | cut -c1-90
echo "== video log (last lines about cam2/cam3)"; journalctl -u fpv-mediamtx --since "-30min" --no-pager -o cat | grep -iE "cam2|cam3|usb|v4l|error|fail" | tail -25 | cut -c1-220
echo "== kernel usb, last 2 h"; journalctl -k --since "-2h" --no-pager -o short | grep -iE "usb|uvc|voltage" | tail -20 | cut -c1-170
echo "== drops whole uptime"; dmesg | grep -E "USB disconnect" | grep -oE "usb [0-9.-]+" | sort | uniq -c
echo "temp $(vcgencmd measure_temp) $(vcgencmd get_throttled) load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "[100%] done"
