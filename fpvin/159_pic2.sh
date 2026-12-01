#timeout 90
C=/boot/firmware/fpv-config.txt
sed -i 's/^video_ev_x10.*/video_ev_x10 = 0/' $C
grep -q "^video_contrast_pct" $C || echo "video_contrast_pct = 115" >> $C
grep -q "^video_denoise" $C || echo "video_denoise = cdn_hq" >> $C
python3 /opt/fpv/apply_config.py 2>&1 | head -1; systemctl restart fpv-mediamtx; sleep 10
grep "rpiCamera" /etc/fpv/mediamtx.yml | tail -4
journalctl -u fpv-mediamtx --since "-20s" --no-pager | grep -i -E "ERR" | tail -3
timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v:0 -show_entries stream=codec_name,width,height -of csv=p=0 rtsp://127.0.0.1:8554/cam 2>&1 | tail -1
echo "[100%] done"
