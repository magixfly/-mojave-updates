#timeout 60
echo "uptime: $(uptime -p)"
echo "serial0 -> $(readlink /dev/serial0)  ttyAMA: $(ls /dev/ttyAMA* 2>/dev/null | tr '\n' ' ')"
echo "pins 4/5: $(pinctrl get 4,5 2>/dev/null | tr '\n' ';')"
echo "services: $(systemctl is-active fpv-bridge fpv-mediamtx fpv-remote fpv-stickpage tailscaled wg-quick@fpvsrv | tr '\n' ' ')"
echo "page: $(curl -s -m 5 http://127.0.0.1:8080/ | grep -o 'PAGE_V = "[^"]*"')"
P=$(ls /dev/ttyAMA3 2>/dev/null || ls /dev/ttyAMA* | grep -v ttyAMA0 | head -1); echo "second line: $P"
[ -n "$P" ] && python3 - "$P" <<'PY'
import serial, sys, time
s = serial.Serial(sys.argv[1], 115200, timeout=0.3)
s.write(b"$V*56\n"); time.sleep(0.4); print("port opens and writes; answer from a board:", s.read(200) or "none (no board soldered on yet)")
PY
echo "throttled: $(vcgencmd get_throttled)  temp: $(vcgencmd measure_temp)"
echo "[100%] done"
