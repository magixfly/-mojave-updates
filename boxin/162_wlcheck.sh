cmd wifi status 2>&1 | head -8
cmd wifi list-scan-results 2>&1 | grep -iE "Optimus|Media|XVII|SSID" | head -8
cmd wifi list-networks 2>&1 | head -10
logcat -d -s CTAP:* CTWW:* WeakWifi:* WlanOrder:* 2>/dev/null | tail -25
dumpsys telephony.registry 2>/dev/null | grep -m3 -iE "mSignalStrength|rsrp"
