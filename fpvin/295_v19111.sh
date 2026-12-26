#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.111.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.111"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.111"' $T/pi/fpvcfg.py && [ -s $T/pi/lights_fw/update.bin ] || { echo "wrong package"; exit 1; }
for d in /opt/fpv /boot/firmware/pi; do cp $T/pi/*.py $T/pi/lights_meta.json $d/ && rm -rf $d/cockpit $d/lights_fw && cp -r $T/pi/cockpit $T/pi/lights_fw $d/ || { echo "copy to $d failed"; exit 1; }; done
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  lights tab: $(curl -s http://127.0.0.1:8080/ | grep -c 'data-tab="Lights"')"
echo "lights: $(curl -s -m 5 http://127.0.0.1:8080/api/lights | cut -c1-230)"
echo "firmware file: $(sha256sum /opt/fpv/lights_fw/update.bin | cut -c1-16)  test button: $(curl -s http://127.0.0.1:8080/ | grep -c lttest)"
curl -s -m 5 -X POST -H "Content-Type: application/json" -H "X-FPV: 1" -d "{\"do\":\"test\"}" http://127.0.0.1:8080/api/lights; sleep 2; echo " -> $(curl -s -m 5 http://127.0.0.1:8080/api/lights | grep -o "\"flags\": [0-9]*")"; curl -s -m 5 -X POST -H "Content-Type: application/json" -H "X-FPV: 1" -d "{\"do\":\"test_stop\"}" http://127.0.0.1:8080/api/lights; echo
journalctl -u fpv-bridge --since "-20s" --no-pager -o cat | grep -iE "error|traceback|lights" | head -5
systemd-run --on-active=20 --unit=fpv-remote-restart-295 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
