#timeout 90
systemctl restart fpv-mediamtx; sleep 10
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v -show_entries packet=pts_time,flags -of csv=p=0 -read_intervals "%+8" rtsp://127.0.0.1:8554/cam 2>/dev/null > /tmp/pk.csv
python3 - <<'PY'
rows = [l.strip().split(",") for l in open("/tmp/pk.csv") if l.strip()]
ts = [float(r[0]) for r in rows if r[0] not in ("", "N/A")]
keys = [float(r[0]) for r in rows if "K" in r[-1] and r[0] not in ("", "N/A")]
span = ts[-1] - ts[0] if len(ts) > 1 else 0
print(f"{len(ts)} pictures in {span:.1f} s = {len(ts)/span if span else 0:.1f} fps; full pictures at {[round(k - ts[0], 2) for k in keys]}")
PY
echo "emergency: $(curl -s -m 5 http://localhost:8080/api/emergency)"
echo "[100%] done"
