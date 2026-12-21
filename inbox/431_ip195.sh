#nobox
ip neigh show 192.168.178.195
curl -s -m 5 -D - http://192.168.178.195/ -o /tmp/p195.html | head -8
head -c 800 /tmp/p195.html | tr -d '\r' ; echo
grep -o '<title>[^<]*' /tmp/p195.html
for p in 5555 8090 8080; do echo -n "$p: "; timeout 3 bash -c "</dev/tcp/192.168.178.195/$p" 2>/dev/null && echo open || echo closed; done
avahi-resolve -a 192.168.178.195 2>/dev/null
