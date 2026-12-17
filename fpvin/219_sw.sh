#timeout 150
C=/boot/firmware/fpv-config.txt
echo "before: $(grep -E '^cam2_pipeline' $C)"; sed -i -E 's/^(cam2_pipeline\s*=\s*)[a-z]+/\1sw/' $C; sync; echo "after:  $(grep -E '^cam2_pipeline' $C)"
python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 10
rd() { timeout $(( $2 + 30 )) ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/$1 -t $2 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1 > /tmp/rd_$1; }
t=$(date +%H:%M:%S); a=$(dmesg | grep -c "USB disconnect")
rd cam 40 & rd cam2 40 & rd cam3 40 & wait
for p in cam cam2 cam3; do echo "$p: $(cat /tmp/rd_$p)"; done
echo "drops: $(( $(dmesg | grep -c 'USB disconnect')-a ))  temp $(vcgencmd measure_temp)  $(vcgencmd get_throttled)  load $(cut -d' ' -f1 /proc/loadavg)"
journalctl -u fpv-mediamtx --since "$t" --no-pager | grep -o "\[usbcam\].*mode [a-z]*" | cut -c1-40,95-140 | sort | uniq -c
echo "[100%] done"
