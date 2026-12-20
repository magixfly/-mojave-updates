#timeout 120
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.71.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'tx_pwm' $T/pi/connsig.py && grep -q 'VERSION = "V1.9.71"' $T/pi/fpvcfg.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 7; grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; echo
sleep 1
echo "== test: a cockpit page connects for 4 s; pin 16 sampled as fast as possible"
python3 - <<'P'
import asyncio, time, mmap, os, struct, aiohttp
# read the pin levels straight from the GPIO register (fast, does not disturb the owner of the pin)
fd = os.open("/dev/gpiomem", os.O_RDONLY | os.O_SYNC); m = mmap.mmap(fd, 4096, mmap.MAP_SHARED, mmap.PROT_READ)
def lev(): return struct.unpack_from("<I", m, 0x34)[0]
def burst(sec):
    out = []; t0 = time.perf_counter()
    while time.perf_counter() - t0 < sec: out.append((time.perf_counter() - t0, lev()))
    return out
def tone(s, pin):
    """groups of toggling: [(start, length, frequency)]"""
    edges = [t for (t, a), (_, b) in zip(s[1:], s[:-1]) if (a >> pin & 1) and not (b >> pin & 1)]
    groups, cur = [], []
    for t in edges:
        if cur and t - cur[-1] > 0.02: groups.append(cur); cur = []
        cur.append(t)
    if cur: groups.append(cur)
    return [(round(g[0], 2), round(g[-1] - g[0], 3), round((len(g) - 1) / (g[-1] - g[0])) if len(g) > 2 else 0) for g in groups]
async def main():
    loop = asyncio.get_running_loop()
    pre = await loop.run_in_executor(None, burst, 0.5); print("before:", tone(pre, 16), "samples/s", len(pre) * 2)
    async with aiohttp.ClientSession() as http:
        async with http.ws_connect("http://127.0.0.1:8080/ws") as ws:
            async def drain():
                async for _ in ws: pass
            d = asyncio.create_task(drain()); s = await loop.run_in_executor(None, burst, 4.0); d.cancel()
    print("connected, beeps (start s, length s, Hz):", tone(s, 16)); print("LED pin 26 high in", round(100 * sum(l >> 26 & 1 for _, l in s) / len(s)), "% of the samples")
asyncio.run(main())
P
systemd-run --on-active=20 --unit=fpv-remote-restart-234 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
sleep 8; echo "after: pin 16 = $(pinctrl get 16 | grep -o 'op.*' | cut -c1-14)"; journalctl -u fpv-bridge --since "-40s" --no-pager | grep -E "signal" | sed 's/.*\]: //' | sort | uniq -c | cut -c1-120
