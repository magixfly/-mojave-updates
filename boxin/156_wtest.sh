cmd wifi reset-connected-score
cmd wifi set-wifi-enabled disabled; sleep 8
echo "after disable:"; ip -o -4 addr | grep -E "wlan|rmnet" | cut -c1-70
dumpsys connectivity | grep -E "Active default network" | head -1
curl -s -m 8 -o /dev/null -w "github %{http_code}\n" https://api.github.com
cmd wifi set-wifi-enabled enabled; sleep 12
echo "after enable:"; ip -o -4 addr | grep -E "wlan|rmnet" | cut -c1-70
