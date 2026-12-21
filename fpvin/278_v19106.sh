#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.106.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.106"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.106"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  home arrow on the picture: $(curl -s http://127.0.0.1:8080/ | grep -c 'function camChange')"
systemd-run --on-active=20 --unit=fpv-remote-restart-278 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
sleep 4; echo "route: $(curl -s -m 5 -o /dev/null -w '%{http_code} %{size_download} bytes' http://127.0.0.1:8080/demo_route.json)"
echo "page mentions demo: $(curl -s http://127.0.0.1:8080/ | grep -c -i demo)"
echo "--- cameras"
echo "paths: $(curl -s -m 5 http://127.0.0.1:8080/api/paths | cut -c1-300)"
echo "places: $(cat /var/lib/fpv/usbcams.json 2>/dev/null | tr -d '\n' | cut -c1-300)"
lsusb | grep -v "hub\|Hub" | cut -c1-90
for d in /dev/video*; do n=$(cat /sys/class/video4linux/$(basename $d)/name 2>/dev/null); echo "  $d $n"; done 2>/dev/null | grep -v "bcm2835\|unicam\|rp1\|pispbe" | head -8
dmesg | grep -i "usb disconnect\|new.*USB device\|Product:" | tail -6 | cut -c1-120
grep -n "paths:" -A30 /etc/fpv/mediamtx.yml | grep -E "^\S*[0-9]+[:-]  [a-z0-9]+:" | cut -c1-60
