#nobox
N=http://192.168.178.209
curl -s -m 6 -H "Content-Type: text/plain" -X POST --data-binary install $N/api/upd; echo
for i in $(seq 1 24); do sleep 8; v=$(curl -s -m 5 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['ver'],d['upd'].get('z'),d['upd'].get('pct'),d['upd'].get('meld',''))" 2>/dev/null); echo "$(date +%T) $v"; case "$v" in V2.71*) break;; esac; done
sleep 80
curl -s -m 6 $N/api/status | python3 -c "
import sys,json
d=json.load(sys.stdin); m=d.get('mt',{})
print(d['ver'],'|',d.get('lauf'),'| pk',d.get('pk'),'| mt alt',m.get('alt'),'armed',m.get('armed'),'|',m.get('dg2','')[:70],'|',d.get('dlText'),d.get('dlPct'))"
