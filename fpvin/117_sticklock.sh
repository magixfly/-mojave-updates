#timeout 60
G=$(ip -4 route show default dev eth1 | awk '{print $3; exit}')
T=$(mktemp -d); cd $T
curl -s -m 8 "http://$G/" -o index.html; for f in js/base/utils.js js/base/ajax_calls.js js/base/layout_manager.js; do curl -s -m 8 "http://$G/$f" -o "$(basename $f)"; done
grep -nEi "lock|attempt|retry|times|exceed|wait|forbid|locked|remain" index.html utils.js ajax_calls.js layout_manager.js | cut -c1-200 | head -30
echo "=== login_done ==="; grep -n "function login_done" -A25 utils.js ajax_calls.js index.html | cut -c1-200 | head -40
echo "[100%] done"
