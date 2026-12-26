#timeout 1200
for i in $(seq 1 110); do
  s=$(cat /run/fpv-backup.json 2>/dev/null); case "$s" in *'"running"'*) ;; *) break;; esac
  [ $((i % 12)) = 0 ] && echo "$(date +%H:%M) $s" | cut -c1-140
  sleep 10
done
cat /run/fpv-backup.json; systemctl is-active fpv-backup
ls -la --time-style=+%d.%m.%H:%M /var/lib/fpv/backup/ | cut -c24-
f=$(ls -t /var/lib/fpv/backup/*.img.gz | head -1); echo "check: $(gzip -t "$f" 2>&1 && echo gzip ok) $(sha256sum "$f" | cut -c1-64)"
df -h / | tail -1
echo "[100%] done"
