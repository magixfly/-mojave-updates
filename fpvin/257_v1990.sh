#timeout 150
C=/boot/firmware/fpv-config.txt; echo "before: $(grep -E "^record_keep_free_mb" $C)"; sed -i -E "s/^(record_keep_free_mb\s*=\s*)[0-9]+/\13500/" $C; sync; echo "after:  $(grep -E "^record_keep_free_mb" $C)"
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.90.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.90"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.90"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  home arrow on the picture: $(curl -s http://127.0.0.1:8080/ | grep -c 'function camChange')"
systemd-run --on-active=20 --unit=fpv-remote-restart-257 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
sleep 4; echo "route: $(curl -s -m 5 -o /dev/null -w '%{http_code} %{size_download} bytes' http://127.0.0.1:8080/demo_route.json)"
echo "clip api: $(curl -s -m 5 http://127.0.0.1:8080/api/demo_clip)"
