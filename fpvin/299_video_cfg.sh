#timeout 30
echo "== video settings stored on the Pi"; grep -E "^(video_width|video_height|video_fps|video_bitrate_kbps|video_idr_period|video_wide|video_shutter_us|video_ev)[a-z_]* *=" /boot/firmware/fpv-config.txt | tr -s ' ' | tr '\n' ';'; echo
echo "== what the page gets"; curl -s -m 5 http://127.0.0.1:8080/api/config | python3 -c 'import sys,json
d=json.load(sys.stdin)
print("; ".join("%s=%s" % (f["key"], f["value"]) for f in d["fields"] if f["key"].startswith("video_")))'
echo "== last saves"; journalctl -u fpv-bridge -u fpv-setup --since "-3h" --no-pager -o short | grep -iE "config|apply|saved|restart" | tail -8 | cut -c1-160
ls -la --time-style=+%d.%m.%H:%M /boot/firmware/fpv-config.txt | cut -c24-
echo "[100%] done"
