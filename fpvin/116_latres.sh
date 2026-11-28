#timeout 40
echo "latency tests:"; curl -s -m 5 http://localhost:8080/api/latency | python3 -c '
import sys,json
for r in json.load(sys.stdin)[-10:]:
    print(r.get("at"), "median", r.get("median"), "min", r.get("min"), "max", r.get("max"), "n", r.get("n"), "net", r.get("net"), r.get("lte"), "rtt", r.get("rtt_ms"), "jb", r.get("jitter_ms"), "dec", r.get("decode_ms"), "fps", r.get("fps"), "kbit", r.get("kbit"), "hz", r.get("screen_hz"), r.get("browser"), r.get("decoder"))'
echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"),d.get("band"))')"
journalctl -u fpv-bridge --no-pager --since "-3h" | grep "\[lte\]" | tail -5
echo "net: $(curl -s -m 5 http://localhost:8080/api/net)"
echo "[100%] done"
