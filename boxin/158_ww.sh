logcat -d -t 20000 | grep -E "CTWW" | tail -4
dumpsys connectivity | grep -E "Active default network" | head -1
ip -o -4 addr | grep -E "wlan|rmnet" | cut -c1-70
