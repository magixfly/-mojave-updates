#timeout 280
T=$(mktemp -d); curl -fsSL https://raw.githubusercontent.com/magixfly/-mojave-updates/carlin/fpv/fpv_pi_V1.9.30.tar.gz -o $T/p.tgz && tar -xzf $T/p.tgz -C $T 2>/dev/null
cp $T/pi/*.py $T/pi/usbcam.sh /opt/fpv/ && rm -rf /opt/fpv/cockpit && cp -r $T/pi/cockpit /opt/fpv/ && cp -r $T/pi/. /boot/firmware/pi/
C=/boot/firmware/fpv-config.txt
meas() {
  sed -i "s/^video_idr_period.*/video_idr_period = $1/" $C && python3 /opt/fpv/apply_config.py >/dev/null 2>&1
  systemctl restart fpv-mediamtx; sleep 10
  for i in 1 2; do
    timeout 25 ffprobe -v error -rtsp_transport tcp -select_streams v -show_entries packet=pts_time,flags -of csv=p=0 -read_intervals "%+8" rtsp://127.0.0.1:8554/cam 2>/dev/null > /tmp/pk.csv
    python3 - "$1" <<'PY'
import sys
rows = [l.strip().split(",") for l in open("/tmp/pk.csv") if l.strip()]
ts = [float(r[0]) for r in rows if r[0] not in ("", "N/A")]
keys = sum(1 for r in rows if "K" in r[-1])
span = (ts[-1] - ts[0]) if len(ts) > 1 else 0
print(f"IDR {sys.argv[1]}: {len(ts)} packets over {span:.1f} s = {len(ts)/span if span else 0:.1f} fps, {keys} full pictures")
PY
  done
}
meas 60; meas 120; meas 60
echo "--- final config: $(grep '^video_idr_period' $C); $(grep rpiCameraIDRPeriod /etc/fpv/mediamtx.yml)"
systemctl restart fpv-bridge; sleep 5
grep -m1 VERSION /opt/fpv/fpvcfg.py; systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage
journalctl -u fpv-mediamtx -n 40 --no-pager | grep -iE "warn|err|fps|drop" | tail -5 | cut -c1-180
echo "[100%] done"
