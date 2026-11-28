echo "avoid=$(settings get global network_avoid_bad_wifi)"
settings put global network_avoid_bad_wifi 1
cmd wifi set-connected-score 10; sleep 10
dumpsys connectivity | grep -E "Active default network" | head -1
ip route get 1.1.1.1 2>/dev/null | head -1
