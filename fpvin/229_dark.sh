#timeout 120
echo "== picture brightness (0 = black, 255 = white)"
for p in cam cam2 cam3; do
  y=$(timeout 25 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$p -frames:v 8 -vf signalstats,metadata=print:file=- -f null - 2>/dev/null | grep -oE "Y(AVG|MAX)=[0-9.]*" | tail -2 | tr '\n' ' ')
  echo "$p: ${y:-no picture}"
done
echo "== iPhone sessions in the last 12 min"
journalctl -u fpv-mediamtx --since "-12min" --no-pager -o short | grep -E "WebRTC" | sed -E 's/^[A-Za-z]+ [0-9]+ ([0-9:]+) .*\[session ([0-9a-f]{4})[0-9a-f]*\] /\1 \2 /; s/, local candidate.*//; s/created by /from /' | cut -c1-80 | tail -24
echo "temp $(vcgencmd measure_temp)"
echo "[100%] done"
