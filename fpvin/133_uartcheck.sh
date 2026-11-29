#timeout 40
grep -nE "enable_uart|dtoverlay=(disable-bt|miniuart-bt|uart)|dtparam=uart" /boot/firmware/config.txt
ls -la /dev/serial* /dev/ttyAMA* /dev/ttyS0 2>&1
grep -o "console=[^ ]*" /boot/firmware/cmdline.txt
systemctl is-active hciuart serial-getty@ttyAMA0 serial-getty@serial0 2>&1 | tr '\n' ' '; echo
grep -nE "^fc_|^serial|uart" /boot/firmware/fpv-config.txt | head
grep -n "serial0\|ttyAMA\|SERIAL\|baud" /opt/fpv/bridge.py | head -8
echo "status fc: $(curl -s -m 5 http://localhost:8080/api/status 2>/dev/null | head -c 200)"
echo "[100%] done"
