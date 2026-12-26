#timeout 900
echo "== journald"; journalctl --header 2>/dev/null | grep -m1 "File path" ; grep -rhE "^(Storage|RuntimeMaxUse)" /etc/systemd/journald.conf /etc/systemd/journald.conf.d/ /usr/lib/systemd/journald.conf.d/ 2>/dev/null | tr '\n' ' '; echo
echo "== timers"; systemctl list-timers --all --no-pager --plain --no-legend | awk '{print $(NF-1), $NF}' | tr '\n' ';'; echo
echo "== remote working copy"; grep -nE "REPO|WORK|clone|/var/lib|/run|/tmp" /opt/fpv/remote.py | head -14 | cut -c1-170
echo "== tmp mounts"; findmnt -rno TARGET,FSTYPE -t tmpfs | tr '\n' ';'; echo
echo "== card writes before"; awk '$3=="mmcblk0"{print "writes",$8,"sectors",$10}' /proc/diskstats
T=$(mktemp -p /run); touch "$T"; sleep 780
echo "== card writes after 13 min"; awk '$3=="mmcblk0"{print "writes",$8,"sectors",$10}' /proc/diskstats
echo "== files written on the card in 13 min"
find / -xdev -newer "$T" 2>/dev/null | grep -vE "^/(proc|sys|run|dev|tmp)(/|$)" | head -60; rm -f "$T"
echo "[100%] done"
