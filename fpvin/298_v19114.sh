#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.114.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.114"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.114"' $T/pi/fpvcfg.py && [ -s $T/pi/cockpit/plan2z.svg ] || { echo "wrong package"; exit 1; }
for d in /opt/fpv /boot/firmware/pi; do cp $T/pi/*.py $T/pi/lights_meta.json $d/ && rm -rf $d/cockpit $d/lights_fw && cp -r $T/pi/cockpit $T/pi/lights_fw $d/ || { echo "copy to $d failed"; exit 1; }; done
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')"
echo "titles: $(for p in / /plan /settings /video; do curl -s http://127.0.0.1:8080$p | grep -o '<title>[^<]*'; done | tr '\n' ' ')"
echo "brand: $(curl -s http://127.0.0.1:8080/ | grep -o 'Mojave<i>[A-Z]*</i>')"
echo "old name left on the pages: $(for p in / /plan /settings /video /classic /plan.svg /plan2.svg /plan2z.svg; do curl -s http://127.0.0.1:8080$p; done | grep -c 'Mojave FPV\|FPV über LTE')"
# only this one name, no list of networks (this log is public)
nmcli dev wifi rescan >/dev/null 2>&1; sleep 4
S=$(nmcli -t -f SSID,SIGNAL dev wifi list 2>/dev/null | grep -i '^mojave-lte:' | head -1 | cut -d: -f2)
echo "network named mojave-lte seen by the Pi: ${S:+yes, signal $S of 100}${S:-no}"
echo "hotspot profiles stored on the Pi: $(nmcli -t -f NAME,TYPE con show | grep -ci 'hotspot\|mojave-lte')  wifi of the Pi works as: $(nmcli -t -g 802-11-wireless.mode con show "$(nmcli -t -g GENERAL.CONNECTION dev show wlan0 2>/dev/null)" 2>/dev/null || echo not connected)"
echo "LTE stick plugged in: $(ip -4 -o addr | grep -c '192.168.100.')"
systemd-run --on-active=20 --unit=fpv-remote-restart-298 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
