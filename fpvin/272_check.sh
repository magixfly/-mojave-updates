#timeout 120
for i in $(seq 1 30); do ping -c 1 -W 1 10.77.0.1 >/dev/null 2>&1 && break; sleep 2; done
HS=$(wg show fpvsrv latest-handshakes | awk '{print $2}'); echo "tunnel: last handshake $(( $(date +%s) - ${HS:-0} )) s ago"
ping -c 8 -i 0.3 -q 10.77.0.1 | tail -2 | tr '\n' ' '; echo
echo "web address without login: $(curl -s -m 12 -o /dev/null -w '%{http_code}, certificate check %{ssl_verify_result}' https://mojave-fpv.duckdns.org/)"
echo "switch path without login: $(curl -s -m 12 -o /dev/null -w '%{http_code}' https://mojave-fpv.duckdns.org/switch/driver)"
echo "video port of the server (UDP 8189) is passed to this Pi: $(timeout 4 bash -c 'echo x > /dev/udp/205.147.201.36/8189' 2>&1 && echo sent)"
