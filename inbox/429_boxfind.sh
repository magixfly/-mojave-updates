#nobox
for ip in 192.168.178.235 192.168.178.236 100.98.59.36; do echo -n "$ip ping: "; ping -c1 -W2 $ip >/dev/null && echo ok || echo no; echo -n "  8090: "; curl -s -m 4 -o /dev/null -w "%{http_code}" http://$ip:8090/; echo; done
ip neigh | grep -v FAILED | head -30
which tailscale && tailscale status 2>/dev/null | head -15
