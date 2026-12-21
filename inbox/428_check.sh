#nobox
echo "== tracker"; curl -s -m 5 http://127.0.0.1:8080/api/state | python3 -c "import sys,json;d=json.load(sys.stdin);print('ver',d.get('ver'),'hw',d.get('hw'))" 2>&1 | head -c 400; echo
echo "== zentrale"; curl -s -m 5 http://127.0.0.1:8080/api/zentrale; echo
grep -E '^zentrale' ~/Bodenstation/config.txt 2>/dev/null
for ip in 192.168.178.176 192.168.178.243; do echo -n "$ip: "; curl -s -m 4 http://$ip:8091/api/ping; echo; done
echo "== uptime"; uptime; df -h / | tail -1
