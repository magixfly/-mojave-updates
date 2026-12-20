#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.89.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.89"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.89"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  home arrow on the picture: $(curl -s http://127.0.0.1:8080/ | grep -c 'function camChange')"
systemd-run --on-active=20 --unit=fpv-remote-restart-254 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
sleep 4; echo "route: $(curl -s -m 5 -o /dev/null -w '%{http_code} %{size_download} bytes' http://127.0.0.1:8080/demo_route.json)"
echo "clip api: $(curl -s -m 5 http://127.0.0.1:8080/api/demo_clip)"
sleep 3; echo "pi: $(curl -s -m 5 http://127.0.0.1:8080/api/status | grep -o "\"pi\": {[^}]*}")"; df -h / | tail -1; du -sh /var/lib/fpv/rec 2>/dev/null; grep record_keep_free_mb /boot/firmware/fpv-config.txt
