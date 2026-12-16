#timeout 200
C="netplan-wlan0-Optimus Prime"
echo "--- profile (password hidden) ---"; grep -v -E "^psk=" "/run/NetworkManager/system-connections/netplan-wlan0-Optimus%20Prime.nmconnection"
grep -v -i -E "password|psk" /etc/netplan/90-NM-*.yaml | grep -E "key-management|auth|band|bssid|macaddress|hidden|passthrough|pmf|sae" | head -12
echo "--- how the FRITZ!Box offers the network ---"
nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY,RSN-FLAGS dev wifi list --rescan yes 2>/dev/null | grep -E "SSID|Optimus|Media" | cut -c1-110
echo "wlan0 MAC now: $(cat /sys/class/net/wlan0/address)  permanent: $(ethtool -P wlan0 2>/dev/null | awk '{print $3}')"
try() { timeout 45 nmcli con up "$C" 2>&1 | tail -1 | cut -c1-150; sleep 3; echo "   wlan0: $(ip -4 -br addr show wlan0 | awk '{print $2,$3}')"; }
echo "--- try 1: as it is ---"; try
if ! ip -4 addr show wlan0 | grep -q "inet "; then
  journalctl -u wpa_supplicant --since "-50s" --no-pager | grep -E "REJECT|WRONG|SAE|TEMP-DISABLED|CONNECTED" | tail -4 | cut -c17-150
  echo "--- try 2: plain WPA2 (no WPA3), as most Pi 4 need with a mixed WPA2/WPA3 network ---"
  nmcli con modify "$C" 802-11-wireless-security.key-mgmt wpa-psk 802-11-wireless-security.pmf 1 2>&1 | tail -1; try
  journalctl -u wpa_supplicant --since "-50s" --no-pager | grep -E "REJECT|WRONG|SAE|TEMP-DISABLED|CONNECTED" | tail -4 | cut -c17-150
fi
nmcli -g 802-11-wireless-security.key-mgmt,802-11-wireless-security.pmf con show "$C" | paste -sd'|'
ip -4 route show default
echo "[100%] done"
