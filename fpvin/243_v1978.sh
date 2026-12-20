#timeout 90
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.78.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.78"' $T/pi/cockpit/index.html && grep -q 'VERSION = "V1.9.78"' $T/pi/fpvcfg.py && grep -q touch_throttle_limit $T/pi/bridge.py || { echo "wrong package"; exit 1; }
mkdir -p /root/fpv-prev-1977 && cp /opt/fpv/*.py /root/fpv-prev-1975/
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/ && cp -r $T/pi/tools /boot/firmware/pi/ 2>/dev/null
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
python3 - <<'P'
import asyncio, json, aiohttp
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            for i in range(8): m = json.loads((await asyncio.wait_for(ws.receive(), 5)).data)
            print({k: m.get(k) for k in ("v", "control_enable", "control_mode", "fc_ok", "touch_speed_kmh", "touch_throttle_pct", "touch_arm_channel", "steer_channel", "throttle_channel")})
        async with s.get("http://127.0.0.1:8080/settings") as r:
            t = await r.text(); print("settings page:", r.status, "group 'Touch control':", "Touch control" in t)
        async with s.get("http://127.0.0.1:8080/") as r:
            t = await r.text(); print("cockpit: keys button", "keysbtn" in t, "| new brake rule", "LET GO, PRESS AGAIN" in t, "| space = stop", "stop + disarm" in t)
asyncio.run(main())
P
journalctl -u fpv-bridge --since "-15s" --no-pager | grep -iE "error|traceback" | head -3
systemd-run --on-active=20 --unit=fpv-remote-restart-243 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
python3 - <<'P'
import sys, struct; sys.path.insert(0, "/opt/fpv")
import bridge, fpvcfg
cfg = fpvcfg.load()[0]; si, ti = cfg["steer_channel"] - 1, cfg["throttle_channel"] - 1
ch = [1500] * 8; ch[si] = 2000; ch[ti] = 1000
o = lambda **k: struct.unpack("<8H", bridge.build_rx_frame(ch, cfg, **k))
print("on the Pi with its settings - full right + full back: keys brake", o(touch=True, brake=True)[ti], "| keys reverse", o(touch=True)[ti], "| steering", o(touch=True)[si], "(transmitter:", o()[si], o()[ti], ")")
print({k: cfg[k] for k in ("touch_speed_kmh", "touch_throttle_pct", "touch_brake_pct", "touch_steer_pct", "touch_steer_speed", "steer_reverse", "touch_steer_reverse")})
P
