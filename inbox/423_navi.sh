#nobox
for i in 1 2 3; do
curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json
d=json.load(sys.stdin)
for k in ('ver','up','uptime','crash','reset','resetGrund','mem','heap','sd','wl','net','dlText','lsText','core','src'):
  if k in d: print(k,'=',str(d[k])[:220])
" 2>&1 | head -20
echo ---; sleep 20
done
curl -s -m 6 http://192.168.178.209/api/status | head -c 1500; echo
