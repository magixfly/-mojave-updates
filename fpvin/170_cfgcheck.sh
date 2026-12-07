#timeout 90
grep -E "^video_|^emergency_" /boot/firmware/fpv-config.txt | cut -c1-44
grep -E "rpiCamera(Width|Height|FPS|Bitrate|Mode|IDR)" /etc/fpv/mediamtx.yml
curl -s -m 5 http://localhost:8080/api/net; echo
echo "--- what leaves the Pi right now (10 s) ---"
D=$(ip -4 route show default | awk '{print $5; exit}'); a=$(cat /sys/class/net/$D/statistics/tx_bytes); sleep 10; b=$(cat /sys/class/net/$D/statistics/tx_bytes); echo "$D: $(( (b-a)*8/10000 )) kbit/s sent"
echo "--- ping to the viewer over Tailscale ---"
tailscale status | grep -E "active" | head -3
P=$(tailscale status | awk '/active/{print $1; exit}'); [ -n "$P" ] && { tailscale ping -c 4 $P 2>&1 | tail -4; ping -c 8 -i 0.3 -q $P | tail -2; }
echo "[100%] done"
