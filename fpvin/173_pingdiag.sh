#timeout 120
grep -E "^video_(width|height|fps|bitrate)" /boot/firmware/fpv-config.txt | cut -c1-34
echo "--- who is connected to the page (port 8080) and to the video (8889) ---"
ss -tnH state established '( sport = :8080 or sport = :8889 )' | awk '{print $3" <- "$4}' | sort | uniq -c
echo "--- tailscale ---"; tailscale status | grep -v offline
for P in $(tailscale status | awk '/active/{print $1}'); do echo "ping $P: $(ping -c 6 -i 0.3 -q $P | tail -1)"; tailscale ping -c 2 $P 2>&1 | tail -1; done
echo "--- answer time of the page program itself (local) ---"
for i in 1 2 3 4 5; do curl -s -o /dev/null -w "%{time_total} " http://127.0.0.1:8080/api/status; done; echo
top -bn1 | head -12 | tail -6
echo "--- queue on the stick ---"; tc -s qdisc show dev eth1 | head -4
echo "[100%] done"
