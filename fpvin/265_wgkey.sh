#timeout 240
# tunnel to the rented server, step 1: tools and a key pair for the Pi. Nothing is switched on yet, no network setting changes.
echo "kernel: $(uname -r)  wireguard module: $(modinfo wireguard 2>/dev/null | grep -c '^filename')"
if ! command -v wg >/dev/null; then DEBIAN_FRONTEND=noninteractive apt-get install -y -q wireguard-tools 2>&1 | tail -2; fi
command -v wg wg-quick
umask 077; mkdir -p /etc/wireguard
[ -s /etc/wireguard/fpv.key ] || wg genkey > /etc/wireguard/fpv.key
echo "pi public key: $(wg pubkey < /etc/wireguard/fpv.key)"
ls -l /etc/wireguard | sed 's/^/  /'
grep -n "webrtc" /opt/fpv/apply_config.py | cut -c1-160 | head -12
ss -lun | grep -E ":8189|:8000|:51820" | awk '{print "udp listen", $4}'
ss -ltn | grep -E ":8080|:8081|:8889|:9997" | awk '{print "tcp listen", $4}'
