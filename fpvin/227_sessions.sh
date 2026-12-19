#timeout 60
echo "== WebRTC sessions, last 12 min (time, event)"
journalctl -u fpv-mediamtx --since "-12min" --no-pager -o short | grep -E "WebRTC" | sed -E 's/^[A-Za-z]+ [0-9]+ ([0-9:]+) .*\[session ([0-9a-f]{4})[0-9a-f]*\] /\1 \2 /; s/local candidate: host\/udp\/([0-9a-f:.]+)\/8189, remote candidate: ([a-z]+)\/udp\/([0-9a-f:.]+)\/.*/L=\1 R=\2 \3/; s/created by /from /' | cut -c1-120 | tail -45
echo "== API: sessions now"
curl -s -m 5 http://127.0.0.1:9997/v3/webrtcsessions/list 2>&1 | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    for s in d.get('items', []): print(s.get('path'), s.get('remoteAddr'), 'sent', s.get('bytesSent'), 'recv', s.get('bytesReceived'), s.get('state'), s.get('created','')[11:19])
    print(len(d.get('items', [])), 'sessions')
except Exception as e: print('no API:', e)
"
grep -nE "^api|^apiAddress|webrtcHandshakeTimeout|webrtcTrackGatherTimeout|udpMaxPayloadSize" /etc/fpv/mediamtx.yml | cut -c1-80
ip -6 -o addr show | awk '{print $2, $4}' | tr '\n' ';'; echo; ip link show tailscale0 | grep -o "mtu [0-9]*"
echo "[100%] done"
