#timeout 60
grep -E "^video_" /boot/firmware/fpv-config.txt
grep -n "rpiCamera" /run/fpv/mediamtx.yml 2>/dev/null || grep -rn "rpiCamera" /etc/fpv/*.yml /opt/fpv/*.yml 2>/dev/null | head -20
ls /usr/share/libcamera/ipa/rpi/vc4/ | grep -i -E "imx290|imx462|imx327"
grep -E "dtoverlay|camera" /boot/firmware/config.txt
/opt/fpv/mediamtx --version 2>&1 | head -1
journalctl -u fpv-mediamtx -b --no-pager | grep -i -E "tuning|sensor|imx|mode" | tail -8
echo "[100%] done"
