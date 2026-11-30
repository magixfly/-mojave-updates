#timeout 180
echo "boot: $(uptime -s)"; cat /proc/cmdline; cat /etc/os-release | grep PRETTY
echo "--- fstab ---"; cat /etc/fstab; findmnt -no SOURCE,FSTYPE,OPTIONS / | cut -c1-100
echo "--- before ---"; free -m | head -2; systemctl get-default
echo "[30%] desktop off"
systemctl set-default multi-user.target
systemctl disable --now lightdm 2>&1 | tail -1; systemctl stop display-manager 2>/dev/null
sleep 5
echo "--- after ---"; free -m | head -2; systemctl get-default
echo "[60%] state"
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote | tr '\n' ' '; echo
systemctl --failed --no-pager | head -8
which tailscale; systemctl is-active tailscaled
lsblk -o NAME,LABEL,FSTYPE,SIZE,MOUNTPOINT
curl -s -m 5 http://localhost:8080/api/lte | cut -c1-200; echo
df -h / | tail -1; vcgencmd get_throttled
echo "[100%] done"
