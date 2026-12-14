#timeout 90
lsblk -b -o NAME,SIZE,FSTYPE,LABEL,PARTUUID,MOUNTPOINT
sfdisk -d /dev/mmcblk0
df -h / /boot/firmware | tail -2; df -B1M --output=used / /boot/firmware | tail -2
cat /boot/firmware/cmdline.txt; cat /etc/fstab
for t in rsync sfdisk mkfs.vfat mkfs.ext4 losetup pigz gzip zstd parted e2fsck resize2fs tune2fs fatlabel; do printf "%s=%s " $t "$(command -v $t >/dev/null && echo y || echo n)"; done; echo
echo "--- first boot resize mechanism ---"
grep -rl "resize" /usr/lib/raspberrypi-sys-mods /usr/share/initramfs-tools /etc/initramfs-tools 2>/dev/null | head -8
ls /usr/lib/raspberrypi-sys-mods 2>/dev/null | head -20
systemctl list-unit-files 2>/dev/null | grep -i -E "resize|repart|firstboot|growfs" | head -8
du -sm /var/lib/fpv /var/log /var/cache/apt /home 2>/dev/null
nproc; free -m | sed -n 2p
echo "[100%] done"
