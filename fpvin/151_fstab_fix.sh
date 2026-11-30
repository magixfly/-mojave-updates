#timeout 120
echo "boot: $(uptime -s)"; cat /proc/cmdline
echo "--- fstab on the card (before) ---"; cat /etc/fstab
cp /etc/fstab /etc/fstab.broken-$(date +%H%M)
cat > /etc/fstab.new <<'F'
proc            /proc           proc    defaults          0       0
PARTUUID=0161d395-01  /boot/firmware  vfat    defaults,nofail          0       2
PARTUUID=0161d395-02  /               ext4    defaults,noatime  0       1
F
blkid | cut -c1-140
if blkid | grep -q 'PARTUUID="0161d395-01"' && blkid | grep -q 'PARTUUID="0161d395-02"'; then
  mv /etc/fstab.new /etc/fstab; sync; echo "fstab replaced"
else echo "PARTUUID mismatch - fstab NOT changed"; fi
echo "--- fstab (after) ---"; cat /etc/fstab; findmnt --verify 2>&1 | tail -5
echo "--- state ---"
findmnt -no SOURCE,FSTYPE,OPTIONS / | cut -c1-120; findmnt -no SOURCE,OPTIONS /boot/firmware | cut -c1-100
ls /etc/systemd/system/*.mount /etc/systemd/system/fpv-bridge.service.d/ 2>&1
systemctl is-active fpv-bridge fpv-mediamtx fpv-remote tailscaled | tr '\n' ' '; echo
systemctl --failed --no-pager | head -12
journalctl -u fpv-mediamtx -b --no-pager | tail -15
lsblk -o NAME,LABEL,SIZE,MOUNTPOINT
echo "[100%] done"
