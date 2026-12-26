#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.113.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.113"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.113"' $T/pi/fpvcfg.py && [ -s $T/pi/cockpit/plan2z.svg ] || { echo "wrong package"; exit 1; }
for d in /opt/fpv /boot/firmware/pi; do cp $T/pi/*.py $T/pi/lights_meta.json $d/ && rm -rf $d/cockpit $d/lights_fw && cp -r $T/pi/cockpit $T/pi/lights_fw $d/ || { echo "copy to $d failed"; exit 1; }; done
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')"
for u in /plan2.svg /plan2z.svg /plan2z.png; do echo "$u -> $(curl -s -o /dev/null -w '%{http_code} %{size_download} bytes' "http://127.0.0.1:8080$u")"; done
echo "board on this Pi: $(curl -s http://127.0.0.1:8080/api/plan | grep -o '"board": "[a-z]*"')  setting offered: $(curl -s -m 5 http://127.0.0.1:8080/api/config | grep -c lights_board)"
echo "zero sheet: $(curl -s http://127.0.0.1:8080/plan2z.svg | grep -o 'Lichter mit[^<]*' | head -1)"
systemd-run --on-active=20 --unit=fpv-remote-restart-297 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
