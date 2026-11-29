#timeout 40
curl -s -m 5 http://localhost:8080/api/latency | python3 -c '
import sys,json
for r in json.load(sys.stdin)[-3:]:
    print(r.get("at"), "median", r.get("median"), "min", r.get("min"), "max", r.get("max"), "n", r.get("n"), "net", r.get("net"), r.get("lte"), "rtt", r.get("rtt_ms"), "jb", r.get("jitter_ms"), "fixed", r.get("fixed_ms"), "moving", r.get("moving_ms"), "kbit", r.get("kbit"), "hz", r.get("screen_hz"))'
echo "fc: $(curl -s -m 5 http://localhost:8080/api/status | python3 -c 'import sys,json;d=json.load(sys.stdin);print({k:d.get(k) for k in ("fc_ok","reason","armed","mode","vbat","fix","sats","lat","lon","lq")})')"
echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"),d.get("band"))')"
echo "[100%] done"
