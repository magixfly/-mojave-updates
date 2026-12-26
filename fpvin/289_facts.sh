#timeout 120
echo "== os"; . /etc/os-release; echo "$PRETTY_NAME | kernel $(uname -r) | $(dpkg --print-architecture)"
echo "== bootloader"; vcgencmd bootloader_version 2>&1 | head -2 | tr '\n' ' '; echo; rpi-eeprom-update 2>&1 | grep -iE "BOOTLOADER|CURRENT|LATEST" | head -4
echo "== boot files"; ls /boot/firmware | grep -iE "initramfs|cmdline|config|tryboot" | tr '\n' ' '; echo; cat /boot/firmware/cmdline.txt | sed 's/PARTUUID=[0-9a-f-]*/PARTUUID=…/'; grep -nE "initramfs|^\[|boot_|os_prefix" /boot/firmware/config.txt | tr '\n' ';' | cut -c1-300; echo
echo "== fstab"; grep -v "^#" /etc/fstab | sed 's/PARTUUID=[0-9a-f-]*/PARTUUID=…/'
echo "== partitions"; lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT /dev/mmcblk0 | cat; sfdisk -l /dev/mmcblk0 2>/dev/null | grep -E "^Disk /|^/dev" | sed 's/  */ /g'
echo "== packages"; dpkg -l overlayroot initramfs-tools busybox cloud-guest-utils e2fsprogs 2>/dev/null | grep "^ii" | awk '{print $2, $3}' | tr '\n' ';'; echo; apt-cache policy overlayroot 2>/dev/null | sed -n 2,3p | tr '\n' ' '; echo
echo "== who wrote to the card in the last 60 s"
T=$(mktemp); touch "$T"; sleep 60
find / -xdev -newer "$T" -type f 2>/dev/null | grep -vE "^/(proc|sys|run|dev|tmp)/" | sed -E 's#/[^/]*$##' | sort | uniq -c | sort -rn | head -25; rm -f "$T"
echo "== state folders"; du -sm /var/lib/fpv /var/lib/fpv/rec /var/lib/fpv/backup /var/lib/tailscale /etc/NetworkManager/system-connections /var/log /var/lib/systemd /var/cache /home 2>/dev/null | tr '\t' ' '
echo "== fpv state files"; ls -la --time-style=+%d.%m.%H:%M /var/lib/fpv | cut -c24- | head -30
echo "== remote state"; systemctl cat fpv-remote 2>/dev/null | grep -E "ExecStart|Environment|WorkingDirectory" | cut -c1-160; ls /var/lib/fpv-remote /opt/fpv-remote 2>/dev/null | head -12
echo "== services writing"; systemctl list-units --type=service --state=running --no-pager --plain --no-legend | awk '{print $1}' | tr '\n' ' '
echo; echo "[100%] done"
