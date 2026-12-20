#timeout 150
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.69.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
[ -f $T/pi/connsig.py ] && grep -q 'VERSION = "V1.9.69"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
mkdir -p /root/fpv-prev-1968 && cp /opt/fpv/*.py /root/fpv-prev-1968/
cp $T/pi/*.py $T/pi/usbcam.sh $T/pi/fullbackup.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp $T/pi/*.py $T/pi/*.sh /boot/firmware/pi/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; grep -nE "^api" /etc/fpv/mediamtx.yml | tr '\n' ' '; echo
systemctl restart fpv-mediamtx fpv-bridge fpv-stickpage; sleep 9; grep -m1 VERSION /opt/fpv/fpvcfg.py
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
journalctl -u fpv-bridge --since "-12s" --no-pager | grep -iE "signal|error|traceback" | sed 's/.*python3\?\[[0-9]*\]: //' | cut -c1-150 | head -5
echo "API: $(curl -s -m 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:9997/v3/webrtcsessions/list)  pins idle: 16=$(pinctrl get 16 | grep -o 'op.*' | cut -c1-12) 26=$(pinctrl get 26 | grep -o 'op.*' | cut -c1-12)"
echo "== test: a cockpit page connects for 6 s (pin levels sampled)"
python3 - <<'P'
import asyncio, subprocess, time, aiohttp
def lvl(p): return 1 if "| hi" in subprocess.run(["pinctrl", "get", str(p)], capture_output=True, text=True).stdout else 0
async def sample(sec, out):
    t0 = time.monotonic()
    while time.monotonic() - t0 < sec:
        out.append((round(time.monotonic() - t0, 2), lvl(16), lvl(26))); await asyncio.sleep(0.015)
def edges(s, i): 
    return [t for (t, *v), (_, *w) in zip(s[1:], s[:-1]) if v[i] == 1 and w[i] == 0]
async def main():
    pre = []; await sample(1.0, pre); print("before: beeper high in", sum(x[1] for x in pre), "of", len(pre), "samples, LED high in", sum(x[2] for x in pre))
    s = []
    async with aiohttp.ClientSession() as http:
        async with http.ws_connect("http://127.0.0.1:8080/ws") as ws:
            async def drain():
                async for _ in ws: pass
            d = asyncio.create_task(drain()); await sample(6.0, s); d.cancel()
    print("connected: beeps start at", edges(s, 0), "s; LED high in", sum(x[2] for x in s), "of", len(s), "samples")
    post = []; await sample(8.0, post); print("after leaving: LED goes off at", next((t for t, b, l in post if l == 0), None), "s; beeps:", edges(post, 0))
asyncio.run(main())
P
systemd-run --on-active=20 --unit=fpv-remote-restart-232 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
