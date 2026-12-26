#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.112.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.112"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.112"' $T/pi/fpvcfg.py && [ -s $T/pi/cockpit/plan2.svg ] || { echo "wrong package"; exit 1; }
for d in /opt/fpv /boot/firmware/pi; do cp $T/pi/*.py $T/pi/lights_meta.json $d/ && rm -rf $d/cockpit $d/lights_fw && cp -r $T/pi/cockpit $T/pi/lights_fw $d/ || { echo "copy to $d failed"; exit 1; }; done
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')"
for u in /plan /plan.svg /plan.png /plan2.svg /plan2.png "/plan?sheet=2"; do echo "$u -> $(curl -s -o /dev/null -w '%{http_code} %{size_download} bytes' "http://127.0.0.1:8080$u")"; done
echo "sheet 1 title: $(curl -s http://127.0.0.1:8080/plan.svg | grep -o 'Blatt 1[^<]*' | head -1 | cut -c1-60)"
echo "sheet 2 title: $(curl -s http://127.0.0.1:8080/plan2.svg | grep -o 'Blatt 2[^<]*' | head -1 | cut -c1-60)"
echo "from outside (as the server would ask): plan $(curl -s -o /dev/null -w '%{http_code}' --interface 10.77.0.2 -H 'X-FPV-Role: driver' http://10.77.0.2:8080/plan 2>/dev/null)"
systemd-run --on-active=20 --unit=fpv-remote-restart-296 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
