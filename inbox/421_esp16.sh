#nobox
cd ~/espbackup
curl -fsSLo fw16.bin "https://raw.githubusercontent.com/magixfly/-mojave-updates/34da6d0/espnow/firmware/ESPNOW_V1.6_KOMPLETT_ab_0x0.bin" || { echo DOWNLOAD FAILED; exit 1; }
echo "340c745f5f79074257ae3426a350feb6c00016cff32eb8b130f4e27d89c8d125  fw16.bin" | sha256sum -c - || { echo CHECKSUM WRONG; exit 1; }
pkill -f "Bodenstation/server.py"; sleep 2
~/.local/bin/esptool --port /dev/ttyACM0 --baud 921600 write-flash 0x0 fw16.bin 2>&1 | grep -E "Wrote|Hash|Hard|rror|Chip" | tail -6
sleep 6
export XDG_RUNTIME_DIR=/run/user/$(id -u)
systemd-run --user --collect -p KillMode=process bash -c "exec python3 ~/Bodenstation/server.py > ~/Bodenstation/server.log 2>&1"
sleep 15
python3 - <<'P'
import serial,time
try:
  s=serial.Serial('/dev/ttyACM0',115200,timeout=1)
except Exception as e:
  print("serial busy (tracker reads it):", e)
P
curl -s -m 5 http://127.0.0.1:8080/api/hw 2>/dev/null | head -c 300; echo
pgrep -fa "Bodenstation/server.py" | head -2
