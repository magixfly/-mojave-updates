#timeout 60
echo "== usb"; lsusb | cut -c1-90
echo "== cameras by id"; ls /dev/v4l/by-id/ 2>&1
echo "== slots"; cat /var/lib/fpv/usbcams.json 2>&1; echo
echo "== page list"; curl -s -m 5 http://127.0.0.1:8080/api/paths; echo
echo "== mediamtx"; curl -s -m 5 http://127.0.0.1:9997/v3/paths/list | python3 -c 'import sys,json
for p in json.load(sys.stdin).get("items",[]): print(p.get("name"), "ready" if p.get("ready") else "NOT ready")' 2>&1 | tr '\n' ';'; echo
grep -nE "^  cam[0-9a-z]*:" /etc/fpv/mediamtx.yml | tr '\n' ' '; echo; ls -l --time-style=+%d.%m.%H:%M /etc/fpv/mediamtx.yml | cut -c20-
echo "== kernel usb, last 3 days"; journalctl -k --since "-3days" --no-pager -o short | grep -iE "new usb device|usb disconnect|Product:|voltage|over-current" | tail -24 | cut -c1-150
echo "== drops"; dmesg | grep -E "USB disconnect" | grep -oE "usb [0-9.-]+" | sort | uniq -c
echo "== setup log"; journalctl -u fpv-setup --since "-3days" --no-pager -o short | tail -8 | cut -c1-200
echo "[100%] done"
