#timeout 120
curl -s -m 3 http://127.0.0.1:8080/api/status 2>/dev/null | grep -q "\"armed\": true" && { echo "car is armed - not installed now"; exit 1; }
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.116.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.116"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.116"' $T/pi/fpvcfg.py && [ -s $T/pi/lights_fw/update.bin ] || { echo "wrong package"; exit 1; }
for d in /opt/fpv /boot/firmware/pi; do cp $T/pi/*.py $T/pi/lights_meta.json $d/ && rm -rf $d/cockpit $d/lights_fw && cp -r $T/pi/cockpit $T/pi/lights_fw $d/ || { echo "copy to $d failed"; exit 1; }; done
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 8; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "page: $(curl -s http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')  switch on the main page: $(curl -s http://127.0.0.1:8080/ | grep -c "id=\"netpick\"")  net now: $(curl -s -m 3 http://127.0.0.1:8080/api/net | cut -c1-140)"
curl -s -m 5 http://127.0.0.1:8080/api/config | python3 -c 'import sys,json,re
d=json.load(sys.stdin); html=open("/opt/fpv/cockpit/index.html",encoding="utf-8").read()
boxes=set(g for m in re.findall(r"class=\"pis\" data-groups=\"([^\"]*)\"", html) for g in m.split("|"))
print("settings groups without a place on the page:", sorted(set(f["group"] for f in d["fields"]) - boxes) or "none")'
systemd-run --on-active=20 --unit=fpv-remote-restart-301 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
