#timeout 120
echo "--- before ---"; ip -4 route show default
nmcli -t -f NAME,TYPE,DEVICE,AUTOCONNECT-PRIORITY connection show
DEV=$(for d in /sys/class/net/*; do drv=$(basename "$(readlink -f $d/device/driver 2>/dev/null)"); case "$drv" in rndis_host|cdc_ether|cdc_ncm) basename $d;; esac; done | head -1)
echo "stick device: ${DEV:-none}"
echo "[40%] profile fpv-lte (metric 700: Wi-Fi with 600 wins)"
nmcli con delete fpv-lte >/dev/null 2>&1
nmcli con add type ethernet con-name fpv-lte ifname '*' match.driver "rndis_host cdc_ether cdc_ncm" \
  connection.autoconnect yes connection.autoconnect-priority 50 ipv4.route-metric 700 ipv6.route-metric 700 2>&1 | tail -1
[ -n "$DEV" ] && nmcli con up fpv-lte ifname $DEV 2>&1 | tail -1
sleep 6
echo "--- after ---"; ip -4 route show default
nmcli -t -f NAME,DEVICE connection show --active
curl -s -m 5 http://localhost:8080/api/net; echo
ping -c 2 -W 3 -I ${DEV:-eth1} -q 1.1.1.1 2>&1 | tail -2
echo "[100%] done"
