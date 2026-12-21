#nobox
for i in 1 2 3 4; do echo -n "$(date +%T) "; curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(d.get('ver'),'|',d.get('lauf'),'|',str(d.get('crash'))[:150],'|',d.get('dlText'),'|',d.get('ls',{}).get('t'),'|',d.get('orte'),'|',d.get('mem'),'|pk',d.get('pk'))" 2>&1 | head -3; sleep 15; done
