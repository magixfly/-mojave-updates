#timeout 40
echo "== existing backups"; ls -la --time-style=+%d.%m.%H:%M /var/lib/fpv/backup/ 2>&1 | cut -c24- | tail -5
echo "== plan"; /bin/bash /opt/fpv/fullbackup.sh --no-rec --plan 2>&1 | tail -2
echo "== start"; curl -s -m 15 -X POST -H "Content-Type: application/json" -d '{"rec":false}' http://127.0.0.1:8080/api/backup/start; echo
sleep 12; curl -s -m 5 http://127.0.0.1:8080/api/backup | cut -c1-300; echo
echo "[100%] done"
