#timeout 120
ip -4 route show default
curl -s -m 5 http://localhost:8080/api/net; echo
curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print({k:d.get(k) for k in ("state","dbm","band","mode","op","rx","tx","sinr","rsrq")})'
echo "--- tailscale peers (direct or relay) ---"
tailscale status | head -12
tailscale netcheck 2>&1 | grep -E "UDP|Nearest|MappingVaries|PortMapping|fra|vie|waw" | head -8
echo "--- ping over the stick / over the default route ---"
for d in eth1 wlan0; do ip link show $d >/dev/null 2>&1 && echo "$d: $(ping -c 5 -i 0.3 -W 3 -I $d -q 1.1.1.1 2>&1 | tail -2 | tr '\n' ' ')"; done
echo "--- upload over the stick (2 MB) ---"
dd if=/dev/zero bs=1M count=2 2>/dev/null | curl -s -m 25 --interface eth1 -o /dev/null -w "up %{speed_upload} B/s in %{time_total}s\n" -X POST --data-binary @- https://speed.cloudflare.com/__up
uptime; vcgencmd get_throttled; vcgencmd measure_temp
echo "[100%] done"
