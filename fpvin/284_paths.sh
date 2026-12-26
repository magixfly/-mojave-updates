#timeout 30
curl -s -m 5 http://127.0.0.1:8080/api/paths; echo
ls /dev/v4l/by-id/ 2>&1 | grep index0
echo "[100%] done"
