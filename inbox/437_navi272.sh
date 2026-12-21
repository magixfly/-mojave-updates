#nobox
N=http://192.168.178.209
curl -s -m 6 -X POST -d check $N/api/upd >/dev/null; sleep 12
curl -s -m 6 -H "Content-Type: text/plain" -X POST --data-binary install $N/api/upd; echo
for i in $(seq 1 24); do sleep 8; v=$(curl -s -m 5 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['ver'])" 2>/dev/null); echo "$(date +%T) $v"; case "$v" in V2.72*) break;; esac; done
sleep 40; curl -s -m 6 $N/api/cfg | python3 -c "import sys,json;d=json.load(sys.stdin);print('mtVerbinden',d.get('mtVerbinden'))"
curl -s -m 6 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);m=d['mt'];print(d['ver'],d['lauf'],'pk',d.get('pk'),'fm',m.get('fm'),'armed',m.get('armed'))"
