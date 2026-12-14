#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.49.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q -- "--plan" $T/pi/fullbackup.sh || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && chmod +x /opt/fpv/fullbackup.sh && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
bash /opt/fpv/fullbackup.sh --no-rec --plan; echo "rc $?"
df -B1M --output=used / | tail -1; du -sm /var/swap /var/lib/fpv/backup 2>/dev/null; losetup -nO BACK-FILE
curl -s -m 5 http://localhost:8080/api/backup; echo
systemd-run --on-active=20 --unit=fpv-remote-restart-177 systemctl restart fpv-remote >/dev/null 2>&1 && echo "remote restart scheduled"
echo "[100%] done"
