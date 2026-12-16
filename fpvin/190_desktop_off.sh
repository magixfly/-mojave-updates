#timeout 150
echo "--- before ---"; free -m | sed -n 2p; systemctl get-default; echo "running services: $(systemctl list-units --type=service --state=running --no-legend | wc -l)"
loginctl list-sessions --no-legend | cut -c1-80; echo "linger: $(loginctl show-user user1 -p Linger 2>/dev/null)"
systemctl list-units --type=service --state=running --no-legend | awk '{print $1}' | tr '\n' ' '; echo
echo "[30%] switching off what only a desktop needs"
OFF="lightdm.service cups.service cups.socket cups.path cups-browsed.service ModemManager.service colord.service udisks2.service packagekit.service accounts-daemon.service rtkit-daemon.service triggerhappy.service triggerhappy.socket glamor-test.service rp1-test.service rpcbind.service rpcbind.socket nfs-blkmap.service wayvnc.service wayvnc-control.service"
for u in $OFF; do systemctl cat $u >/dev/null 2>&1 && { systemctl disable --now $u >/dev/null 2>&1; echo -n "$u "; }; done; echo
systemctl disable nfs-client.target >/dev/null 2>&1
echo "[55%] no automatic login on the screen of the Pi (that login started the desktop helpers)"
raspi-config nonint do_boot_behaviour B1 2>&1 | tail -1
loginctl disable-linger user1 2>/dev/null
G="wireplumber.service pipewire.service pipewire-pulse.service pipewire.socket pipewire-pulse.socket filter-chain.service rpi-connect.service rpi-connect-wayvnc.service rpi-connect-wayvnc-watcher.path xdg-desktop-portal.service gvfs-daemon.service"
systemctl --global mask $G >/dev/null 2>&1
loginctl terminate-user user1 2>/dev/null; sleep 4
echo "--- after ---"; free -m | sed -n 2p; systemctl get-default; echo "running services: $(systemctl list-units --type=service --state=running --no-legend | wc -l)"
systemctl list-units --type=service --state=running --no-legend | awk '{print $1}' | tr '\n' ' '; echo
ps -u user1 -o args= 2>/dev/null | cut -c1-80 | head -5; echo "(processes of user1: $(ps -u user1 --no-headers 2>/dev/null | wc -l))"
echo "--- FPV still fine? ---"
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote NetworkManager tailscaled ssh avahi-daemon | tr '\n' ' '; echo
systemctl is-enabled fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote NetworkManager tailscaled ssh | tr '\n' ' '; echo
curl -s -m 5 -o /dev/null -w "cockpit -> %{http_code}\n" http://localhost:8080/; tailscale ip -4 | head -1
systemctl --failed --no-legend | head -5
echo "restart of the Pi in 40 s to prove that it starts cleanly like this"
systemd-run --on-active=40 --unit=fpv-reboot-190 systemctl reboot >/dev/null 2>&1
echo "[100%] done"
