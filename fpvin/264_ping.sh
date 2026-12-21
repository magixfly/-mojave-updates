#timeout 150
ip -4 -br addr | grep -v "^lo\|tailscale" | awk '{print $1, $2}' | sed 's/[0-9]*\.[0-9]*\.[0-9]*\.\([0-9]*\)/x.x.x.\1/'
ip route show default | awk '{print "default via", $5, "metric", $NF}'
for IF in $(ip -4 -br addr | awk '$1!="lo" && $1!~/tailscale|wg/ && $2=="UP" {print $1}'); do
  echo "--- over $IF"
  for T in "Vienna-Interxion(Alwyzon) 86.106.182.189" "Nuremberg(Hetzner) nbg1-speed.hetzner.com" "Falkenstein(Hetzner) fsn1-speed.hetzner.com" "Frankfurt(1.1.1.1-anycast) 1.1.1.1"; do
    set -- $T; R=$(ping -I $IF -c 12 -i 0.3 -W 2 -q $2 2>&1 | tail -2 | tr '\n' ' ')
    echo "$1: $(echo "$R" | sed -E 's/.* ([0-9]+)% packet loss.*= ([0-9.]+)\/([0-9.]+)\/([0-9.]+)\/([0-9.]+) ms.*/loss \1 %, min \2, avg \3, max \4 ms/' | cut -c1-90)"
  done
done
