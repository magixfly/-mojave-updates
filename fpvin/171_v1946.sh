#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.46.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "playoutDelayHint" $T/pi/cockpit/video.html || { echo "wrong package"; exit 1; }
echo "[50%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
curl -s -m 5 -o /dev/null -w "/video -> %{http_code}, %{size_download} bytes\n" http://localhost:8080/video; curl -s -m 5 -o /dev/null -w "whep reachable -> %{http_code}\n" -X OPTIONS http://localhost:8889/cam/whep
curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"),d.get("mode"),d.get("band"))'
systemd-run --on-active=20 --unit=fpv-remote-restart-171 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
