#timeout 30
python3 -c "import lgpio; print('lgpio ok')" 2>&1 | tail -1
python3 -c "import gpiozero; print('gpiozero ok')" 2>&1 | tail -1
which pinctrl gpioset 2>&1 | tr '\n' ' '; echo
pinctrl get 26 2>&1 | cut -c1-80
grep -nE "^(api|apiAddress)" /etc/fpv/mediamtx.yml; ss -ltn | grep -c ":9997"
id -nG $(systemctl show -p User --value fpv-bridge 2>/dev/null || echo root) 2>&1 | cut -c1-100; systemctl show -p User --value fpv-bridge
echo "[100%] done"
