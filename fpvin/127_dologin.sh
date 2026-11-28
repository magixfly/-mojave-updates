#timeout 60
G=$(ip -4 route show default dev eth1 | awk '{print $3; exit}')
T=$(mktemp -d); cd $T
curl -s -m 8 "http://$G/" -o index.html; curl -s -m 8 "http://$G/js/base/utils.js" -o utils.js; curl -s -m 8 "http://$G/js/base/ajax_calls.js" -o ajax.js
echo "=== utils.js 1-135 ==="; sed -n 1,135p utils.js | cut -c1-260
echo "=== ajax getAuthType / authentication ==="; grep -n "function getAuthType\|function authentication" -A22 ajax.js | cut -c1-200 | head -60
echo "=== index.html login handler ==="; grep -n "doLogin\|btnLogin\|loginfailed\|passwd\|password" index.html | cut -c1-240 | head -25
L=$(grep -n "doLogin(" index.html | head -1 | cut -d: -f1); [ -n "$L" ] && sed -n "$((L-25)),$((L+10))p" index.html | cut -c1-220
echo "[100%] done"
