#timeout 120
echo "boot: $(uptime -s)"
findmnt -no SOURCE,FSTYPE,OPTIONS / | cut -c1-160
raspi-config nonint get_overlay_now; echo "(0 = write protection active)"
findmnt -no SOURCE,OPTIONS /media/fpvrec; findmnt -no OPTIONS /media/root-ro | cut -d, -f1; grep " /media/root-ro" /proc/mounts | cut -c1-90; findmnt -no SOURCE /var/log/journal; findmnt -no OPTIONS /boot/firmware
systemctl is-active fpv-bridge fpv-mediamtx fpv-stickpage fpv-remote tailscaled | tr '\n' ' '; echo
echo "tailscale: $(tailscale ip -4)"; echo "lte: $(curl -s -m 5 http://localhost:8080/api/lte | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("state"),d.get("dbm"))')"
echo "rec: $(curl -s -m 5 http://localhost:8080/api/rec | python3 -c 'import sys,json;d=json.load(sys.stdin);print("stick", d.get("stick"), d.get("free_mb"), "MB free")')"
echo "--- keep test: write a file, keep it, look at the protected card ---"
echo "persist test $(date +%T)" > /etc/fpv/persist-test.txt
python3 /opt/fpv/persist.py /etc/fpv/persist-test.txt
L=$(python3 -c "import sys; sys.path.insert(0,'/opt/fpv'); import persist; print(persist.lower_dir())"); echo "protected card at: $L"
cat "$L/etc/fpv/persist-test.txt"; findmnt -no OPTIONS "$L" | cut -d, -f1
rm /etc/fpv/persist-test.txt; python3 /opt/fpv/persist.py /etc/fpv/persist-test.txt >/dev/null; ls "$L/etc/fpv/" 
free -m | head -2; df -h / | tail -1
journalctl --list-boots --no-pager | tail -3
echo "[100%] done"
