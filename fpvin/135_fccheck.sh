#timeout 60
grep -nE "^msp_|^control_mode|^fc_" /boot/firmware/fpv-config.txt
journalctl -u fpv-bridge --no-pager --since "-20min" | grep -iE "msp|fc|serial" | tail -6 | cut -c1-160
echo "--- raw bytes from FC for 3 s (bridge paused) ---"
systemctl stop fpv-bridge; sleep 1
python3 - <<'PY'
import serial, time
s = serial.Serial("/dev/serial0", 115200, timeout=0.2)
s.reset_input_buffer()
s.write(b"$M<\x00\x01\x01")          # MSP_API_VERSION request (MSP v1)
time.sleep(0.3); a = s.read(200)
s.write(b"$M<\x00\x6a\x6a")          # MSP_RAW_GPS
time.sleep(0.3); b = s.read(200)
t = time.time(); c = b""
while time.time() - t < 2: c += s.read(500)
print("answer API_VERSION:", a[:40].hex(" ") or "none")
print("answer RAW_GPS:", b[:40].hex(" ") or "none")
print("other bytes in 2 s:", len(c), c[:30].hex(" "))
PY
systemctl start fpv-bridge; sleep 4
echo "fc: $(curl -s -m 5 http://localhost:8080/api/status | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("fc_ok"),d.get("reason"),d.get("sats"))')"
echo "[100%] done"
