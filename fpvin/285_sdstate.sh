#timeout 30
echo "== root"; findmnt -no SOURCE,FSTYPE,OPTIONS / | cut -c1-160; findmnt -no SOURCE,FSTYPE,OPTIONS /boot/firmware | cut -c1-120
echo "== overlay"; grep -c overlayroot /proc/cmdline; raspi-config nonint get_overlay_now 2>&1 | head -1
echo "== other mounts"; findmnt -rno TARGET,SOURCE,FSTYPE,OPTIONS | grep -E "fpv|/var/log|/tmp |usb|sd[a-z]" | cut -c1-150
echo "== recordings"; grep -E "^record_" /boot/firmware/fpv-config.txt | tr -s ' ' | tr '\n' ';'; echo; df -h /var/lib/fpv | tail -1
echo "== journal"; grep -E "^(Storage|SystemMaxUse)" /etc/systemd/journald.conf /etc/systemd/journald.conf.d/* 2>/dev/null | head -4
echo "== swap"; swapon --noheadings 2>&1 | head -3
echo "== fs errors since boot"; dmesg | grep -ciE "ext4-fs error|i/o error|mmc.*error"
echo "[100%] done"
