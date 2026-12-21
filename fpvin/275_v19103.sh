#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.103.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.103"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.103"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  home arrow on the picture: $(curl -s http://127.0.0.1:8080/ | grep -c 'function camChange')"
systemd-run --on-active=20 --unit=fpv-remote-restart-275 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
sleep 4; echo "route: $(curl -s -m 5 -o /dev/null -w '%{http_code} %{size_download} bytes' http://127.0.0.1:8080/demo_route.json)"
ls -l /var/lib/fpv/demo_clip.* 2>/dev/null | awk '{print "  on the Pi before:", $5, $9}'
rm -f /var/lib/fpv/demo_clip.mp4 /var/lib/fpv/demo_clip.json /var/lib/fpv/demo_clip.mp4.part /var/lib/fpv/demo_clip.json.part; sync
echo "demo video files left on the Pi: $(ls /var/lib/fpv/demo_clip* 2>/dev/null | wc -l)"
sleep 3; echo "video address now: $(curl -s -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/demo_clip.mp4)   api: $(curl -s -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/api/demo_clip)   demo route: $(curl -s -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/demo_route.json)"
echo "page mentions the demo video: $(curl -s http://127.0.0.1:8080/ | grep -c 'demovid\|demo_clip\|dvpick')"
