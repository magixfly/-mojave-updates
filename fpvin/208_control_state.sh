#timeout 40
grep -E "^(control_|msp_|throttle_limit|steer_|throttle_ch|failsafe|ground_timeout|lq_)" /boot/firmware/fpv-config.txt | cut -c1-34 | tr -s ' ' | tr '\n' ';'; echo
python3 - <<'P'
import asyncio, json, aiohttp
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            m = {}
            for i in range(10): m = json.loads((await asyncio.wait_for(ws.receive(), 5)).data)
            print({k: m.get(k) for k in ("fc_ok", "armed", "mode", "reason", "ctl", "control", "lq", "v") if k in m})
            print("keys:", sorted(m.keys()))
asyncio.run(main())
P
ls -l /dev/serial0 /dev/ttyAMA0 /dev/ttyS0 2>&1 | cut -c1-90
echo "[100%] done"
