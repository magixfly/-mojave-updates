#timeout 40
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MODEL,MOUNTPOINT,TRAN
grep -nE "FPV_REC|rec_dir|record_dir|/var/lib/fpv" /opt/fpv/recorder.py /opt/fpv/bridge.py /etc/systemd/system/fpv-bridge.service 2>/dev/null | head
du -sh /var/lib/fpv/rec 2>/dev/null
grep -nE "state|done|seen" /opt/fpv/remote.py | grep -iE "path|file|json" | head -5
echo "[100%] done"
