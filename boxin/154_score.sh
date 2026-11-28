cmd wifi help 2>/dev/null | grep -A3 -E "set-connected-score|reset-connected-score" | head -8
cmd wifi set-connected-score 20; sleep 6
dumpsys connectivity | grep -E "Active default network" | head -1
ip route get 1.1.1.1 2>/dev/null | head -1
curl -s -m 8 -o /dev/null -w "github %{http_code} %{time_total}s\n" https://api.github.com
