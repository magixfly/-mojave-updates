#nobox
curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json
d=json.load(sys.stdin)
for k in ('ver','lauf','neustarts','crash','dlText','wlAbbr','mem'): print(k,'=',str(d.get(k,''))[:200])"
