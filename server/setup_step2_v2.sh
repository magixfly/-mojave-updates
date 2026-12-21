#!/bin/bash
# Mojave FPV - lock out an address after wrong passwords at the web login. Start with:  sudo bash step2.sh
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
# "switch user": /switch/driver lets only the driver in, /switch/viewer only the viewer - the browser then asks for the other login
if ! grep -q "/switch/driver" /etc/caddy/Caddyfile; then
  [ -s /etc/caddy/Caddyfile.before-ban ] || cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.before-ban
  python3 - <<'PY'
import re
p = "/etc/caddy/Caddyfile"; s = open(p).read()
h = {u: re.search(r"^\s*%s\s+(\S+)\s*$" % u, s, re.M).group(1) for u in ("driver", "viewer")}
blk = "".join("\t\t@sw_%s path /switch/%s\n\t\thandle @sw_%s {\n\t\t\troute {\n\t\t\t\tbasicauth {\n\t\t\t\t\t%s %s\n\t\t\t\t}\n\t\t\t\tredir * / 302\n\t\t\t}\n\t\t}\n" % (u, u, u, u, h[u]) for u in ("driver", "viewer"))
i = s.index("\t\t@video path"); open(p, "w").write(s[:i] + blk + s[i:])
PY
fi
if ! caddy validate --config /etc/caddy/Caddyfile >/dev/null 2>/tmp/caddy.err; then
  echo "    STOP: the web server does not accept the change - taking it back:"; tail -2 /tmp/caddy.err
  [ -s /etc/caddy/Caddyfile.before-ban ] && cp /etc/caddy/Caddyfile.before-ban /etc/caddy/Caddyfile; exit 1
fi
systemctl reload caddy || systemctl restart caddy
# one request to the site itself, so that the list is started (v1 asked the wrong door and found no list)
NAME=$(awk '/^[^#[:space:]].*\{[[:space:]]*$/ {print $1; exit}' /etc/caddy/Caddyfile)
sleep 2; curl -s -o /dev/null -m 8 --resolve "$NAME:443:127.0.0.1" "https://$NAME/" || true; sleep 2
if [ ! -e /var/log/caddy/access.log ]; then touch /var/log/caddy/access.log; chown caddy:caddy /var/log/caddy/access.log; echo "    note: list of requests was still empty - started it by hand"; fi
echo "    requests written down so far: $(wc -l < /var/log/caddy/access.log)"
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
