#timeout 120
echo "boot: $(uptime -s)"; findmnt -no SOURCE,OPTIONS /boot/firmware
grep -nE "boot/firmware|^PARTUUID" /etc/fstab
echo "--- repair boot partition (FAT) ---"
umount /boot/firmware && fsck.vfat -a -w /dev/mmcblk0p1; echo "fsck exit $?"; mount /boot/firmware && echo "mounted again"
echo "--- boot partition must never block the start again: nofail ---"
sed -i -E '/\/boot\/firmware/ s/(vfat[[:space:]]+)defaults/\1defaults,nofail/' /etc/fstab
grep -n "boot/firmware" /etc/fstab
echo "--- root partition: full check on next start (fsck.mode=force once) ---"
touch /forcefsck
echo "--- remove fsck.mode=skip again ---"
sed -i 's/ fsck.mode=skip//' /boot/firmware/cmdline.txt && cat /boot/firmware/cmdline.txt
sync
echo "[100%] done"
