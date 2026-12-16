#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.52.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "enterpictureinpicture" $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
curl -s -m 5 http://localhost:8080/ | grep -c enterpictureinpicture
systemd-run --on-active=20 --unit=fpv-remote-restart-200 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
