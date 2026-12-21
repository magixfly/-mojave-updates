#!/bin/bash
# Mojave FPV - setup of the rented server (Ubuntu 24.04). Start with:  sudo bash setup_v1.sh
# It installs a tunnel (WireGuard) for the car and a web server (Caddy) that asks for a login and passes page and video to the car.
# It can be started again at any time; it keeps the tunnel key and asks for the passwords again.
set -euo pipefail
PI_PUB="m4ms5cHSIuR3cKZAPyUmOj0bHsJmjBi92oTv1ETZzTs="          # public key of the Pi in the car (not a secret)
PI=10.77.0.2; ME=10.77.0.1
step() { echo; echo "[$1/6] $2"; }
[ "$(id -u)" = 0 ] || { echo "Please start it like this:  sudo bash $0"; exit 1; }

step 1 "Installing programs (takes a minute) ..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null
apt-get install -y -q wireguard-tools caddy iptables curl >/dev/null
echo "    ok: $(caddy version | cut -d' ' -f1), $(wg --version | cut -d' ' -f1-2)"

step 2 "Web address"
IP=$(curl -4 -fsS -m 8 https://api.ipify.org || ip -4 route get 1.1.1.1 | awk '{for (i=1;i<NF;i++) if ($i=="src") print $(i+1)}')
AUTO="$(echo "$IP" | tr . -).sslip.io"
echo "    This server has the address $IP."
echo "    Type the name you made at duckdns.org (for example mojave-fpv.duckdns.org)."
read -rp "    Name (just press Enter to use $AUTO): " NAME
NAME=${NAME:-$AUTO}; NAME=$(echo "$NAME" | tr 'A-Z' 'a-z' | sed 's#^https\?://##; s#/.*##')
GOT=$(getent ahostsv4 "$NAME" | awk '{print $1; exit}' || true)
[ "$GOT" = "$IP" ] || { echo "    STOP: the name $NAME points to '${GOT:-nothing}', not to $IP. Enter $IP at duckdns.org and start again."; exit 1; }
echo "    ok: $NAME points to this server"

step 3 "Passwords (they are not shown while you type)"
ask() { local a b; while :; do read -rsp "    $1 password (at least 12 characters): " a; echo; read -rsp "    again: " b; echo
          [ "$a" = "$b" ] && [ ${#a} -ge 12 ] && { REPLY=$a; return; }; echo "    not the same or too short - once more"; done; }
ask "DRIVER";  H1=$(caddy hash-password --plaintext "$REPLY")
ask "VIEWER";  H2=$(caddy hash-password --plaintext "$REPLY"); REPLY=

step 4 "Tunnel for the car"
umask 077; mkdir -p /etc/wireguard
[ -s /etc/wireguard/server.key ] || wg genkey > /etc/wireguard/server.key
OUT=$(ip -4 route show default | awk '{print $5; exit}')
R1="-t nat -%s PREROUTING -i $OUT -p udp --dport 8189 -j DNAT --to-destination $PI:8189"
R2="-t nat -%s POSTROUTING -o wg0 -p udp -d $PI --dport 8189 -j MASQUERADE"
R3="-%s FORWARD -i $OUT -o wg0 -p udp -d $PI --dport 8189 -j ACCEPT"
R4="-%s FORWARD -i wg0 -o $OUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT"
up=""; down=""; for r in "$R1" "$R2" "$R3" "$R4"; do up="$up iptables $(printf -- "$r" A);"; down="$down iptables $(printf -- "$r" D);"; done
cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = $ME/24
ListenPort = 51820
PrivateKey = $(cat /etc/wireguard/server.key)
PostUp =$up
PostDown =$down

[Peer]
# the Pi in the car
PublicKey = $PI_PUB
AllowedIPs = $PI/32
EOF
echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-fpv.conf; sysctl -q -p /etc/sysctl.d/99-fpv.conf
systemctl enable -q wg-quick@wg0; systemctl restart wg-quick@wg0
if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then ufw allow 80,443/tcp >/dev/null; ufw allow 51820,8189/udp >/dev/null; echo "    firewall (ufw): ports opened"; fi
echo "    ok: tunnel is waiting for the car"

step 5 "Web server with login"
umask 022
cat > /etc/caddy/Caddyfile <<EOF
# Mojave FPV - made by setup_v1.sh
$NAME {
	basicauth {
		driver $H1
		viewer $H2
	}
	route {
		# the Pi believes this line only because it comes out of the tunnel; whatever the browser sent under this name is replaced
		request_header X-FPV-Role {http.auth.user.id}
		@viewer_settings {
			path /settings /settings/*
			expression \`{http.auth.user.id} != "driver"\`
		}
		respond @viewer_settings "Driver login needed" 403
		@video path /v/* /cam/* /cam2/* /cam3/* /mic/*
		@viewer_write {
			not method GET HEAD OPTIONS
			not path /v/* /cam/* /cam2/* /cam3/* /mic/*
			expression \`{http.auth.user.id} != "driver"\`
		}
		respond @viewer_write "Viewer: watching only" 403
		handle_path /v/* {
			reverse_proxy $PI:8889
		}
		handle @video {
			reverse_proxy $PI:8889
		}
		handle_path /settings/* {
			reverse_proxy $PI:8081
		}
		handle {
			reverse_proxy $PI:8080
		}
	}
}
EOF
caddy validate --config /etc/caddy/Caddyfile >/dev/null 2>/tmp/caddy.err || { echo "    STOP: the web server does not accept its settings:"; tail -3 /tmp/caddy.err; exit 1; }
systemctl enable -q caddy; systemctl restart caddy
echo "    ok: web server runs"

step 6 "Done"
echo
echo "=================================================================="
echo " Send these three lines to Claude (they are not secret):"
echo "   server address : $IP"
echo "   web name       : $NAME"
echo "   server key     : $(wg pubkey < /etc/wireguard/server.key)"
echo "=================================================================="
echo " The car is not connected yet - Claude does that next."
