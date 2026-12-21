#timeout 120
grep -l "apply_config" /etc/systemd/system/*.service 2>/dev/null | xargs -r grep -H "^Exec" | cut -c1-170
cp /etc/fpv/mediamtx.yml /root/mediamtx.yml.before-268
U=$(grep -l "apply_config" /etc/systemd/system/*.service 2>/dev/null | head -1 | xargs -r basename)
if [ -n "$U" ]; then systemctl restart "$U" 2>&1 | tail -1; else python3 /opt/fpv/apply_config.py 2>&1 | tail -2; fi
sleep 2; echo "settings: $(grep -h webrtcAdditionalHosts /etc/fpv/mediamtx.yml)"; diff /root/mediamtx.yml.before-268 /etc/fpv/mediamtx.yml | cut -c1-120
systemctl restart fpv-mediamtx; sleep 6
echo "video server: $(systemctl is-active fpv-mediamtx)  port 8889: $(ss -ltn | grep -c ':8889')"
if [ "$(systemctl is-active fpv-mediamtx)" != active ] || ! ss -ltn | grep -q ":8889"; then
  echo "does not start - back to the settings from before"; journalctl -u fpv-mediamtx -n 4 --no-pager | cut -c1-200; rm -f /var/lib/fpv/outside_ip; cp /root/mediamtx.yml.before-268 /etc/fpv/mediamtx.yml; systemctl restart fpv-mediamtx; sleep 5; echo "video server now: $(systemctl is-active fpv-mediamtx)"; exit 0
fi
# ask for a picture the way a browser does and look which addresses the video server offers
SDP=$(printf 'v=0\r\no=- 1 1 IN IP4 127.0.0.1\r\ns=-\r\nt=0 0\r\na=group:BUNDLE 0\r\nm=video 9 UDP/TLS/RTP/SAVPF 96\r\nc=IN IP4 0.0.0.0\r\na=mid:0\r\na=recvonly\r\na=rtcp-mux\r\na=rtpmap:96 H264/90000\r\na=fmtp:96 packetization-mode=1;profile-level-id=42e01f\r\na=ice-ufrag:abcd\r\na=ice-pwd:abcdefghijklmnopqrstuvwx\r\na=fingerprint:sha-256 00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF\r\na=setup:actpass\r\n')
curl -s -m 15 -X POST -H "Content-Type: application/sdp" --data-binary "$SDP" http://127.0.0.1:8889/cam/whep | grep "a=candidate" | awk '{print "  offered:", $5, $6, $8}' | sed -E 's/(192\.168\.[0-9]+\.)[0-9]+/\1x/; s/(100\.[0-9]+\.)[0-9]+\.[0-9]+/\1x.x/'
