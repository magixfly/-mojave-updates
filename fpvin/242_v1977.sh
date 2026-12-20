#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.77.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.77"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.77"' $T/pi/fpvcfg.py && grep -q touch_throttle_limit $T/pi/bridge.py || { echo "wrong package"; exit 1; }
mkdir -p /root/fpv-prev-1976 && cp /opt/fpv/*.py /root/fpv-prev-1975/
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/ && cp -r $T/pi/tools /boot/firmware/pi/ 2>/dev/null
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
python3 - <<'P'
import asyncio, json, aiohttp
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            for i in range(8): m = json.loads((await asyncio.wait_for(ws.receive(), 5)).data)
            print({k: m.get(k) for k in ("v", "control_enable", "control_mode", "fc_ok", "touch_speed_kmh", "touch_throttle_pct", "touch_arm_channel", "touch_brake_pct", "steer_channel", "throttle_channel")})
        async with s.get("http://127.0.0.1:8080/settings") as r:
            t = await r.text(); print("settings page:", r.status, "group 'Touch control':", "Touch control" in t)
        async with s.get("http://127.0.0.1:8080/") as r:
            t = await r.text(); print("cockpit: keys button", "keysbtn" in t, "| key logic", "function keyLogic" in t)
asyncio.run(main())
P
journalctl -u fpv-bridge --since "-15s" --no-pager | grep -iE "error|traceback" | head -3
systemd-run --on-active=20 --unit=fpv-remote-restart-242 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
