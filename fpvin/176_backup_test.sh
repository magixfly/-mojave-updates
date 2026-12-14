#timeout 1700
A=http://localhost:8080/api/backup
echo "start: $(curl -s -m 10 -X POST -H 'X-FPV: 1' -H 'Content-Type: application/json' -d '{"rec":false}' $A/start)"
t0=$(date +%s); last=""
while :; do
  sleep 10; s=$(curl -s -m 5 $A); st=$(echo "$s" | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d["state"],d.get("pct"),d.get("stage"))')
  k=$(echo "$st" | cut -d' ' -f1-2); [ "$k" != "$last" ] && echo "$(( $(date +%s)-t0 ))s  $st" && last="$k"
  case "$st" in running*) ;; *) break;; esac
  [ $(( $(date +%s)-t0 )) -gt 1300 ] && { echo "too slow - stopping"; curl -s -X POST -H 'X-FPV: 1' $A/cancel; break; }
done
echo "took $(( $(date +%s)-t0 )) s"; cat /run/fpv-backup.json; ls -la /var/lib/fpv/backup/
journalctl -u fpv-backup --no-pager 2>/dev/null | tail -5
F=$(ls /var/lib/fpv/backup/*.img.gz 2>/dev/null | head -1); [ -n "$F" ] || { echo "NO FILE"; exit 1; }
echo "--- download headers ---"; curl -s -m 10 -D - -o /dev/null -r 0-99 $A/download | grep -i -E "^HTTP|content-(type|encoding|length|disposition|range)"
echo "--- verify: unpack and look inside ---"
V=/var/lib/fpv/backup/verify.img; zcat "$F" > $V; ls -la $V; du -m $V | cut -f1
sfdisk -d $V | grep -E "label-id|start"
L=$(losetup -Pf --show -r $V); sleep 1; mkdir -p /run/bkv/r /run/bkv/b
e2fsck -fn ${L}p2 2>&1 | tail -2
mount -o ro ${L}p2 /run/bkv/r && mount -o ro ${L}p1 /run/bkv/b
df -h /run/bkv/r /run/bkv/b | tail -2
cat /run/bkv/b/cmdline.txt; echo; cat /run/bkv/r/etc/fstab
ls -la /run/bkv/r/opt/fpv | head -8; ls /run/bkv/r/etc/systemd/system/multi-user.target.wants/ | tr '\n' ' '; echo
cat /run/bkv/r/etc/fpv/from-backup.txt; ls -la /run/bkv/r/usr/local/sbin/
echo "files: image $(find /run/bkv/r -xdev | wc -l)  /  live $(find / -xdev 2>/dev/null | wc -l)"
echo "tailscale state: $(ls /run/bkv/r/var/lib/tailscale 2>/dev/null | wc -l) files; NM connections: $(ls /run/bkv/r/etc/NetworkManager/system-connections 2>/dev/null | wc -l); netplan: $(ls /run/bkv/r/etc/netplan 2>/dev/null | wc -l)"
diff <(cd / && find etc opt/fpv usr/bin -xdev 2>/dev/null | sort) <(cd /run/bkv/r && find etc opt/fpv usr/bin 2>/dev/null | sort) | head -8
cmp /opt/fpv/bridge.py /run/bkv/r/opt/fpv/bridge.py && echo "bridge.py identical"
cmp /boot/firmware/kernel8.img /run/bkv/b/kernel8.img && echo "kernel identical"
umount /run/bkv/b /run/bkv/r; losetup -d $L; rm -f $V; rmdir /run/bkv/r /run/bkv/b /run/bkv
systemctl is-active fpv-bridge fpv-mediamtx | tr '\n' ' '; df -h / | tail -1
echo "[100%] done"
