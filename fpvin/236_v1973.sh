#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.73.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
[ -f $T/pi/cockpit/plan.svg ] && grep -q 'VERSION = "V1.9.73"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
for u in /plan /plan.svg /plan.png /api/plan; do echo "$u -> $(curl -s -o /dev/null -m 5 -w '%{http_code} %{content_type} %{size_download} bytes' http://127.0.0.1:8080$u)"; done
curl -s http://127.0.0.1:8080/ | grep -c 'href="/plan"' | sed 's/^/link in the cockpit menu: /'
journalctl -u fpv-bridge --since "-12s" --no-pager | grep -iE "error|traceback" | head -3
systemd-run --on-active=20 --unit=fpv-remote-restart-236 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
echo "as set on this Pi: $(curl -s -m 5 http://127.0.0.1:8080/api/plan)"; curl -s http://127.0.0.1:8080/plan | grep -c "data-g=" | sed "s/^/part switches on the page: /"
