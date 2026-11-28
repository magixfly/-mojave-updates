#timeout 60
G=$(ip -4 route show default dev eth1 | awk '{print $3; exit}')
T=$(mktemp -d); cd $T
curl -s -m 8 "http://$G/" -o index.html; for f in js/base/utils.js js/base/ajax_calls.js js/base/layout_manager.js; do curl -s -m 8 "http://$G/$f" -o "$(basename $f)"; done
for s in $(grep -oE 'src="js/[^"]+\.js"' index.html | sed 's/src="//;s/"$//'); do curl -s -m 8 "http://$G/$s" -o "x_$(basename $s)"; done
grep -nEi "logout|log_out|signout|Action=" *.js index.html | cut -c1-220 | head -25
echo "=== session timeout hints ==="; grep -nEi "timeout|idle|session" utils.js layout_manager.js | cut -c1-160 | head -12
echo "lte now: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"))')"
echo "[100%] done"
