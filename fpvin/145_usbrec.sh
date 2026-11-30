#timeout 300
set -e
D=/dev/sda
[ "$(lsblk -dno TRAN $D)" = "usb" ] || { echo "STOP: $D is not a USB device"; exit 1; }
S=$(lsblk -dnbo SIZE $D); [ "$S" -gt 50000000000 ] && [ "$S" -lt 60000000000 ] || { echo "STOP: size $S is not the 53.7 GB stick"; exit 1; }
findmnt -rno SOURCE | grep -q "^$D" && umount ${D}* 2>/dev/null || true
echo "--- erase and format the USB stick ($D, $((S/1000000000)) GB) ---"
wipefs -a ${D}1 >/dev/null 2>&1 || true; wipefs -a $D >/dev/null
parted -s $D mklabel gpt mkpart fpvrec ext4 1MiB 100%
sleep 2; partprobe $D; sleep 2
mkfs.ext4 -F -q -L FPVREC -m 1 ${D}1
echo "--- mount it at /media/fpvrec (no problem at start if it is missing) ---"
mkdir -p /media/fpvrec
sed -i '/FPVREC/d; /\/var\/log\/journal/d' /etc/fstab
echo "LABEL=FPVREC /media/fpvrec ext4 defaults,noatime,nofail,commit=5,x-systemd.device-timeout=10s 0 2" >> /etc/fstab
systemctl daemon-reload; mount /media/fpvrec
mkdir -p /media/fpvrec/rec /media/fpvrec/journal
echo "--- recordings to the stick ---"
mkdir -p /etc/systemd/system/fpv-bridge.service.d
printf '[Service]\nEnvironment=FPV_REC=/media/fpvrec/rec\n' > /etc/systemd/system/fpv-bridge.service.d/usbrec.conf
echo "--- system messages (journal) to the stick ---"
cp -a /var/log/journal/. /media/fpvrec/journal/ 2>/dev/null || true
echo "/media/fpvrec/journal /var/log/journal none bind,nofail,x-systemd.requires=media-fpvrec.mount 0 0" >> /etc/fstab
systemctl daemon-reload; mount /var/log/journal; systemctl restart systemd-journald
systemctl restart fpv-bridge; sleep 6
set +e
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT $D; findmnt /var/log/journal | tail -1
systemctl show fpv-bridge -p Environment | tr ' ' '\n' | grep FPV_REC
systemctl is-active fpv-bridge fpv-mediamtx; df -h /media/fpvrec | tail -1
echo "[100%] done"
