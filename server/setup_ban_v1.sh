#!/bin/bash
# Mojave FPV - lock out an address after wrong passwords at the web login. Start with:  sudo bash ban.sh
# 5 wrong passwords within 10 minutes -> that address cannot reach the web pages for 10 minutes.
# The same guard also watches the remote login to this server (ssh), with the usual rule of Ubuntu.
set -euo pipefail
TRIES=5; MINUTES=10
step() { echo; echo "[$1/4] $2"; }
[ "$(id -u)" = 0 ] || { echo "Please start it like this:  sudo bash $0"; exit 1; }
[ -s /etc/caddy/Caddyfile ] || { echo "STOP: the web server is not set up yet (run the first setup)."; exit 1; }

step 1 "Installing the guard (fail2ban) ..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null; apt-get install -y -q fail2ban >/dev/null
echo "    ok: $(fail2ban-client --version | head -1)"

step 2 "Web server writes down every request"
mkdir -p /var/log/caddy; chown caddy:caddy /var/log/caddy
if ! grep -q "/var/log/caddy/access.log" /etc/caddy/Caddyfile; then
  cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.before-ban
  awk 'BEGIN{d=0} {print} !d && /^[^#[:space:]].*\{[[:space:]]*$/ {print "\tlog {\n\t\toutput file /var/log/caddy/access.log {\n\t\t\troll_size 5mb\n\t\t\troll_keep 3\n\t\t}\n\t}"; d=1}' /etc/caddy/Caddyfile.before-ban > /etc/caddy/Caddyfile
fi
if ! caddy validate --config /etc/caddy/Caddyfile >/dev/null 2>/tmp/caddy.err; then
  echo "    STOP: the web server does not accept the change - taking it back:"; tail -2 /tmp/caddy.err
  [ -s /etc/caddy/Caddyfile.before-ban ] && cp /etc/caddy/Caddyfile.before-ban /etc/caddy/Caddyfile; exit 1
fi
systemctl reload caddy || systemctl restart caddy
sleep 1; curl -s -o /dev/null -m 5 http://127.0.0.1/ || true; sleep 1
[ -e /var/log/caddy/access.log ] || { echo "    STOP: the web server writes no list of requests"; exit 1; }
echo "    ok"

step 3 "Rule for the guard"
cat > /etc/fail2ban/filter.d/caddy-fpv.conf <<'EOF'
# Mojave FPV: a wrong password at the web login. A request without any password (the browser's first knock) does not count.
[Definition]
failregex = ^.*"remote_ip":"<HOST>",.*"Authorization":\[.*"status":401,.*$
ignoreregex =
datepattern = "ts":{EPOCH}
EOF
cat > /etc/fail2ban/jail.d/caddy-fpv.conf <<EOF
[caddy-fpv]
enabled  = true
filter   = caddy-fpv
logpath  = /var/log/caddy/access.log
backend  = auto
port     = http,https
maxretry = $TRIES
findtime = $((MINUTES * 60))
bantime  = $((MINUTES * 60))
EOF
systemctl enable -q fail2ban; systemctl restart fail2ban; sleep 3
echo "    ok"

step 4 "Check"
fail2ban-client status caddy-fpv | sed 's/^/    /'
echo
echo "=================================================================="
echo " Done: $TRIES wrong passwords in $MINUTES minutes lock an address for $MINUTES minutes."
echo " Who is locked now:        sudo fail2ban-client status caddy-fpv"
echo " Let an address in again:  sudo fail2ban-client set caddy-fpv unbanip 1.2.3.4"
echo "=================================================================="
