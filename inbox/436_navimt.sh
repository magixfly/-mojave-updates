#nobox
for i in 1 2 3 4 5 6; do curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json,time
d=json.load(sys.stdin); m=d.get('mt',{})
print(time.strftime('%T'),'pk',d.get('pk'),'fm',repr(m.get('fm')),'armed',m.get('armed'),'aktiv',m.get('aktiv'),'alt',m.get('alt'),'lq',m.get('lq'),'gps',m.get('gps'),'ch',m.get('ch'),'|',m.get('dg2','')[:90])" 2>&1|head -2; sleep 6; done
