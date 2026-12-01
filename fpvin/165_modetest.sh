#timeout 200
Y=/etc/fpv/mediamtx.yml; cp $Y /tmp/mtx.bak
grep -E "^video_(width|height|fps)" /boot/firmware/fpv-config.txt | cut -c1-30
rpicam-hello --list-cameras 2>&1 | sed -n 1,12p
count() { timeout 30 ffmpeg -v error -rtsp_transport tcp -i rtsp://127.0.0.1:8554/cam -t 6 -c copy -f null - -stats 2>&1 | tr '\r' '\n' | grep -o "frame= *[0-9]*" | tail -1; }
try() { # fps
  cp /tmp/mtx.bak $Y
  sed -i "s/rpiCameraWidth:.*/rpiCameraWidth: 1280/; s/rpiCameraHeight:.*/rpiCameraHeight: 720/; s/rpiCameraFPS:.*/rpiCameraFPS: $1/; s/rpiCameraIDRPeriod:.*/rpiCameraIDRPeriod: $1/" $Y
  sed -i "s/^\(    \)rpiCameraWidth: 1280/&\n\1rpiCameraMode: '1920:1080'/" $Y
  systemctl restart fpv-mediamtx; sleep 8
  echo "== 720p from the whole sensor, asked $1 fps: $(count) in 6 s"
  journalctl -u fpv-mediamtx --since "-20s" --no-pager | grep -i -E "mode|ERR|selected|1920x1080|1280x720" | tail -4 | cut -c40-220
}
try 60; try 30
cp /tmp/mtx.bak $Y; python3 /opt/fpv/apply_config.py >/dev/null 2>&1; systemctl restart fpv-mediamtx; sleep 8
echo "restored: $(grep -E 'rpiCamera(Width|FPS|Mode)' $Y | tr -s ' ' | tr '\n' ';')"; systemctl is-active fpv-mediamtx
echo "[100%] done"
