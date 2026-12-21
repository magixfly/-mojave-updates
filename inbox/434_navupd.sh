#nobox
N=http://192.168.178.209
curl -s -m 6 -X POST -d install $N/api/upd; echo
for i in 1 2 3 4 5 6; do sleep 5; curl -s -m 5 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['ver'],json.dumps(d.get('upd'))[:300])"; done
