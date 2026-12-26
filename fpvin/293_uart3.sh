#timeout 60
# Second serial line of the Pi for the light board: GPIO 4 (pin 7) = TX, GPIO 5 (pin 29) = RX.
# One line in /boot/firmware/config.txt, then one restart. Way back: delete the line "dtoverlay=uart3" (also possible on a PC, the file is on the small FAT part of the card).
C=/boot/firmware/config.txt
echo "before: serial0 -> $(readlink /dev/serial0)  ttyAMA: $(ls /dev/ttyAMA* 2>/dev/null | tr '\n' ' ')"
echo "pins 4/5 now: $(pinctrl get 4,5 2>/dev/null | tr '\n' ';')"
ls /boot/firmware/overlays/uart3.dtbo >/dev/null 2>&1 && echo "overlay file is there" || { echo "overlay file uart3.dtbo missing - nothing changed"; exit 1; }
if grep -q "^dtoverlay=uart3" $C; then echo "line already there"; else
  cp $C /boot/firmware/config.txt.before-uart3
  tail -c1 $C | read -r _ || echo >> $C
  printf '\n# FPV: second serial line for the light board (GPIO 4 = TX pin 7, GPIO 5 = RX pin 29)\n[all]\ndtoverlay=uart3\n' >> $C
  sync; echo "line added:"; tail -4 $C
fi
systemd-run --on-active=45 --unit=fpv-reboot-293 systemctl reboot >/dev/null 2>&1 && echo "restart of the Pi in 45 s"
echo "[100%] done"
