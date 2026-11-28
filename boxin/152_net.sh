dumpsys wifi | grep -m2 -E "mWifiInfo|SSID:" | cut -c1-220
ip -o -4 addr | grep -vE " lo " | cut -c1-90
dumpsys connectivity | grep -E "^  NetworkAgentInfo" | cut -c1-120
dumpsys telephony.registry | grep -E "mDataConnectionState" | head -1
