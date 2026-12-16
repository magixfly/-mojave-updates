#timeout 60
dmesg -T | grep -B6 -A3 "1-1.1: USB disconnect" | tail -32 | cut -c1-150
echo "--- other kernel warnings since start ---"
dmesg -T | grep -i -E "over-current|under-voltage|voltage|error -|EMI|babble|xhci.*(err|died)|descriptor read|not accepting" | tail -8 | cut -c1-150
vcgencmd measure_volts; vcgencmd measure_temp; vcgencmd pmic_read_adc 2>/dev/null | head -4
echo "drops total: $(dmesg | grep -c '1-1.1: USB disconnect') since $(uptime -s)"
echo "[100%] done"
