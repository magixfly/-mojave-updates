#timeout 120
echo "boot: $(uptime -s)"; journalctl -b --no-pager | grep -iE "e2fsck|fsck|recovering|orphan|clean" | head -12 | cut -c1-160; findmnt -no SOURCE,OPTIONS /boot/firmware
grep -nE "boot/firmware|^PARTUUID" /etc/fstab
echo "--- repair boot partition (FAT) ---"
umount /boot/firmware && fsck.vfat -a -w /dev/mmcblk0p1; echo "fsck exit $?"; mount /boot/firmware && echo "mounted again"
echo "--- boot partition must never block the start again: nofail ---"
sed -i -E '/\/boot\/firmware/ s/(vfat[[:space:]]+)defaults/\1defaults,nofail/' /etc/fstab
grep -n "boot/firmware" /etc/fstab
echo "--- remove fsck.mode=skip/force again ---"
sed -i 's/ fsck.mode=skip//; s/ fsck.mode=force//' /boot/firmware/cmdline.txt && cat /boot/firmware/cmdline.txt
sync
echo "[100%] done"
