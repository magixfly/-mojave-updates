#timeout 60
G=$(ip -4 route show default dev eth1 | awk '{print $3; exit}')
curl -s -m 8 "http://$G/js/base/utils.js" | sed -n 135,200p | cut -c1-260
echo "=== how xml GET requests are sent (getData / getXML) ==="
curl -s -m 8 "http://$G/js/base/ajax_calls.js" | grep -n "function getData\|function getXML\|function getStatusXML\|xml_action.cgi?method=get" -A14 | cut -c1-200 | head -45
echo "[100%] done"
