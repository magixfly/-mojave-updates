#timeout 90
ip -br addr | grep -v "^lo"; ip -4 route show default
echo "--- radio / devices ---"; nmcli radio; rfkill list | paste - - - | cut -c1-90; nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev
echo "--- connections ---"; nmcli -t -f NAME,TYPE,AUTOCONNECT,AUTOCONNECT-PRIORITY,FILENAME con show | cut -c1-150
for c in $(nmcli -t -f NAME,TYPE con show | grep wireless | cut -d: -f1); do echo "[$c] $(nmcli -g connection.permissions,802-11-wireless-security.psk-flags,connection.autoconnect,802-11-wireless.ssid con show "$c" 2>/dev/null | paste -sd'|')"; done
echo "--- what NetworkManager and wpa said since this start ---"
journalctl -b -u NetworkManager --no-pager | grep -i -E "wlan0|wifi|secret|agent|supplicant|rfkill|radio|auth" | tail -22 | cut -c17-190
journalctl -b -u wpa_supplicant --no-pager | tail -5 | cut -c17-160
cat /var/lib/NetworkManager/NetworkManager.state 2>/dev/null | tr '\n' ' '; echo
ls -la /etc/netplan/ /etc/NetworkManager/system-connections/ /run/NetworkManager/system-connections/ 2>/dev/null | grep -v "^total" | cut -c1-110
echo "[100%] done"
