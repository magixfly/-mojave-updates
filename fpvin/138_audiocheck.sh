#timeout 60
python3 -c "import numpy; print('numpy', numpy.__version__)" 2>&1
which aplay; aplay -l 2>&1 | head -12
grep -nE "dtparam=audio|dtoverlay=(hifiberry|max98357|i2s)" /boot/firmware/config.txt
free -m | head -2; uptime
echo "[100%] done"
