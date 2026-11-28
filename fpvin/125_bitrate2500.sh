#timeout 90
C=/boot/firmware/fpv-config.txt
sed -i "s/^video_idr_period.*/video_idr_period   = 60        # full picture every N frames (60 at 60 fps = once per second)/" $C
sed -i "s/^video_bitrate_kbps.*/video_bitrate_kbps = 2500      # 2500 = 2.5 Mbit\/s (test 28.11. for less delay over LTE, before 4000)/" $C
grep -E "^video_(idr_period|bitrate_kbps)" $C
echo "emergency: $(curl -s -m 5 http://localhost:8080/api/emergency)"
python3 /opt/fpv/apply_config.py 2>&1 | grep -v "not created" | tail -1
systemctl restart fpv-mediamtx; sleep 8
grep -E "rpiCamera(FPS|Bitrate|IDRPeriod)" /etc/fpv/mediamtx.yml
systemctl is-active fpv-mediamtx fpv-bridge
echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"),d.get("band"))')"
echo "[100%] done"
