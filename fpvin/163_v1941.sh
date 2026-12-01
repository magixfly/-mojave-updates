#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.41.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q "V1.9.41: the bar must not push" $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
echo "[50%] install"
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
grep -E "^video_(width|height|fps|bitrate)" /boot/firmware/fpv-config.txt
systemd-run --on-active=20 --unit=fpv-remote-restart-163 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
