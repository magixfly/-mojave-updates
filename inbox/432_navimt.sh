#nobox
for i in 1 2 3; do curl -s -m 6 http://192.168.178.209/api/status | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(d.get('ver'),'pk',d.get('pk'),'mt',json.dumps(d.get('mt'))[:300],'|',d.get('dlText'),d.get('dlPct'),'|',d.get('ls',{}))" 2>&1 | head -3; sleep 10; done
