#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.68.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'rel="icon"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.68"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
echo "[20%] package ok"
mkdir -p /root/fpv-prev-1967 && cp /opt/fpv/fpvcfg.py /opt/fpv/cockpit/*.html /root/fpv-prev-1967/
cp $T/pi/fpvcfg.py /opt/fpv/ && cp $T/pi/cockpit/*.html /opt/fpv/cockpit/ && cp $T/pi/fpvcfg.py /boot/firmware/pi/ && cp $T/pi/cockpit/*.html /boot/firmware/pi/cockpit/
sync; echo "[50%] files copied (video keeps running)"
systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
P=$(python3 -c "import sys;sys.path.insert(0,'/opt/fpv');import fpvcfg;print(fpvcfg.load()['web_port'])" 2>/dev/null || echo 8080)
echo "[80%] icon in cockpit page: $(curl -s -m 8 http://127.0.0.1:$P/ | grep -c 'rel=.icon.')  (1 = ok, port $P)"
systemd-run --on-active=20 --unit=fpv-remote-restart-230 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
