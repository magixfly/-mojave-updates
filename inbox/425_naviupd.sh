#nobox
N=http://192.168.178.209
curl -s -m 6 -X POST -d check $N/api/upd; echo
for i in $(seq 1 12); do sleep 5; u=$(curl -s -m 6 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['ver'],d['upd'].get('online'))" 2>/dev/null); echo "$u"; case "$u" in *V2.57*) break;; esac; done
curl -s -m 6 -X POST -d install $N/api/upd; echo
for i in $(seq 1 30); do sleep 6; v=$(curl -s -m 5 $N/api/status | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['ver'],d['upd'].get('pct'),d['upd'].get('meld',''))" 2>/dev/null); echo "$(date +%T) $v"; case "$v" in V2.57*) break;; esac; done
