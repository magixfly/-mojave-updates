#timeout 90
U=user1; X="sudo -u $U XDG_RUNTIME_DIR=/run/user/$(id -u $U) systemctl --user"
S="wireplumber.service pipewire.service pipewire-pulse.service pipewire.socket pipewire-pulse.socket filter-chain.service rpi-connect-wayvnc.service rpi-connect-wayvnc-watcher.path"
echo "before: $(ps -eo args | grep -c -E '^/usr/bin/(pipewire|wireplumber)')  desktop sound/camera helpers running"
$X stop $S 2>&1 | grep -v "not loaded" | head -3
systemctl --global mask $S 2>&1 | tail -2
sleep 2; pkill -u $U -x pipewire 2>/dev/null; pkill -u $U -x wireplumber 2>/dev/null; pkill -u $U -x pipewire-pulse 2>/dev/null; sleep 2
echo "after:  $(ps -eo args | grep -c -E '^/usr/bin/(pipewire|wireplumber)')  running"
ps -eo user,args | grep -E "pipewire|wireplumber|wayvnc|rpi-connect" | grep -v grep | cut -c1-100
journalctl --since "-8s" --no-pager | grep -c "rpi-connect-wayvnc" | sed 's/^/wayvnc restart lines in the last 8 s: /'
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage | tr '\n' ' '; echo
echo "sound of the car (USB microphone) still found: $(arecord -l 2>/dev/null | grep -c '^card')"
echo "[100%] done"
