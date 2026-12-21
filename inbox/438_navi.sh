#nobox
for i in 1 2 3 4; do curl -s -m 6 http://192.168.178.209/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);m=d['mt'];print(d['ver'],d['lauf'],'pk',d.get('pk'),'fm',m.get('fm'),'armed',m.get('armed'),'crash',d.get('crash','')[:70])" 2>/dev/null || echo "$(date +%T) not reachable"; sleep 15; done
