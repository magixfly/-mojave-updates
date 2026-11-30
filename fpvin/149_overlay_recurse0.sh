#timeout 120
echo "--- who keeps the protected card busy ---"
fuser -vm /media/root-ro 2>&1 | head -15
grep -E " /media/root-ro" /proc/mounts | cut -c1-120
echo "--- write protection only for the system, not for USB stick and boot partition ---"
mount -o remount,rw /boot/firmware && sed -i 's/overlayroot=tmpfs\( \|$\)/overlayroot=tmpfs:recurse=0\1/' /boot/firmware/cmdline.txt && sync
cat /boot/firmware/cmdline.txt
systemd-run --on-active=60 --unit=fpv-reboot-149 systemctl reboot >/dev/null 2>&1 && echo "reboot scheduled"
echo "[100%] done"
