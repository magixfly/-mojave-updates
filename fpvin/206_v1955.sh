#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.55.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'id="pitag"' $T/pi/cockpit/index.html || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
python3 - <<'P'
import asyncio, json, aiohttp
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            for i in range(60):
                m = json.loads((await asyncio.wait_for(ws.receive(), 5)).data)
                if i in (5, 59): print("pi:", m.get("pi"), "version", m.get("v"))
asyncio.run(main())
P
journalctl -u fpv-bridge --since "-20s" --no-pager | grep -i "error\|traceback" | head -3
echo "temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  cam2: $(grep -E '^cam2_(width|height)' /boot/firmware/fpv-config.txt | tr -d ' ' | tr '\n' ' ')"
systemd-run --on-active=20 --unit=fpv-remote-restart-206 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
