#timeout 200
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.97.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T || { echo "download failed"; exit 1; }
grep -q 'PAGE_V = "V1.9.97"' $T/pi/cockpit/index.html && grep -q 'outside_host_line' $T/pi/apply_config.py || { echo "wrong package"; exit 1; }
cp $T/pi/*.py /opt/fpv/ && cp $T/pi/*.py /boot/firmware/pi/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/cockpit /boot/firmware/pi/
sync; systemctl restart fpv-bridge fpv-stickpage; sleep 6; echo "[30%] package: $(grep -m1 VERSION /opt/fpv/fpvcfg.py)  $(systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' ')"

# tunnel to the rented server. Own name (fpvsrv), only the one address 10.77.0.1 goes through it - the normal way to the internet is not touched.
umask 077
cat > /etc/wireguard/fpvsrv.conf <<EOF
[Interface]
Address = 10.77.0.2/32
PrivateKey = $(cat /etc/wireguard/fpv.key)
MTU = 1280

[Peer]
# rented server in Vienna
PublicKey = Pa1rBFlIJ7reH84vPEtnzxeqMtZP3EZ0FH5nBqyw2mg=
Endpoint = 205.147.201.36:51820
AllowedIPs = 10.77.0.1/32
PersistentKeepalive = 25
EOF
umask 022
wg-quick down fpvsrv >/dev/null 2>&1
wg-quick up fpvsrv 2>&1 | tail -3 | sed 's/^/  /'
ok=0; for i in $(seq 1 15); do ping -c 1 -W 1 10.77.0.1 >/dev/null 2>&1 && { ok=1; break; }; sleep 1; done
HS=$(wg show fpvsrv latest-handshakes | awk '{print $2}')
echo "[50%] tunnel: answer from the server = $ok, last handshake $( [ "${HS:-0}" -gt 0 ] && echo "$(( $(date +%s) - HS )) s ago" || echo never )"
if [ $ok != 1 ]; then wg-quick down fpvsrv 2>&1 | tail -1; echo "TUNNEL DOES NOT WORK - switched off again, nothing else changed"; systemd-run --on-active=20 --unit=fpv-remote-restart-266 systemctl restart fpv-remote >/dev/null 2>&1; exit 0; fi
ping -c 10 -i 0.3 -q 10.77.0.1 | tail -1 | sed 's/^/  through the tunnel: /'
ip route get 1.1.1.1 | head -1 | sed -E 's/src [0-9.]+/src x/; s/^/  way to the internet still: /'
systemctl enable -q wg-quick@fpvsrv 2>&1 | tail -1; echo "  starts with the Pi: $(systemctl is-enabled wg-quick@fpvsrv)"

# video: tell browsers outside the server's address
systemctl cat fpv-mediamtx 2>/dev/null | grep -E "^Exec" | cut -c1-150 | sed 's/^/  /'
echo 205.147.201.36 > /var/lib/fpv/outside_ip
systemctl restart fpv-mediamtx; sleep 6
Y=$(grep -rl "webrtcLocalUDPAddress" /run /etc/fpv /opt/fpv/*.yml /var/lib/fpv 2>/dev/null | head -1)
echo "[80%] video server: $(systemctl is-active fpv-mediamtx), settings file $Y: $(grep -h webrtcAdditionalHosts $Y 2>/dev/null)"
if [ "$(systemctl is-active fpv-mediamtx)" != active ] || ! ss -ltn | grep -q ":8889"; then
  echo "  video server does not start with the new line - taking it out again"; journalctl -u fpv-mediamtx -n 4 --no-pager | cut -c1-200; rm -f /var/lib/fpv/outside_ip; systemctl restart fpv-mediamtx; sleep 5; echo "  video server now: $(systemctl is-active fpv-mediamtx)"
fi
echo "  from the Pi to the web address without login: $(curl -s -m 12 -o /dev/null -w '%{http_code} (401 = login asked, as it should be), certificate check %{ssl_verify_result} (0 = good)' https://mojave-fpv.duckdns.org/)"
systemd-run --on-active=20 --unit=fpv-remote-restart-266 systemctl restart fpv-remote >/dev/null 2>&1
echo "[100%] done"
