#nobox
curl -s -m 6 http://192.168.178.209/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(sorted(d.keys()))"
for i in $(seq 1 16); do
curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json,time
d=json.load(sys.stdin)
print(time.strftime('%H:%M:%S'), *[str(d.get(k,''))[:70] for k in ('laufzeit','up','crash','dlText','lsText','wlAbbr','zustand','fahrt','areas')], sep=' | ')
" 2>&1 | head -2
sleep 12
done
