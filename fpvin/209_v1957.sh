#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.57.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'the two reverse switches also work' $T/pi/bridge.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 6; grep -m1 VERSION /opt/fpv/fpvcfg.py
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
python3 - <<'P'
import asyncio, json, aiohttp
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            for i in range(8): m = json.loads((await asyncio.wait_for(ws.receive(), 5)).data)
            print({k: m.get(k) for k in ("v", "steer_reverse", "throttle_reverse", "steer_channel", "throttle_channel", "fc_ok", "reason")})
asyncio.run(main())
P
systemd-run --on-active=20 --unit=fpv-remote-restart-209 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
