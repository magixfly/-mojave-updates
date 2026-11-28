#timeout 120
echo "emergency picture: $(curl -s -m 5 http://localhost:8080/api/emergency)"
echo "net: $(curl -s -m 5 http://localhost:8080/api/net)"
C=/boot/firmware/fpv-config.txt
sed -i "s/^video_idr_period.*/video_idr_period = 120/" $C && grep '^video_idr_period' $C
python3 /opt/fpv/apply_config.py 2>&1 | grep -v "not created" | tail -1
grep -E "rpiCamera(FPS|IDRPeriod|Width)" /etc/fpv/mediamtx.yml | head -3
echo "(the cockpit switches between normal and emergency picture by itself; normal = 60 fps, full picture every 120 = 2 s)"
echo "[100%] done"
