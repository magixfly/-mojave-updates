#!/bin/bash
# Mojave - start page ("jump page") with links, behind the DRIVER login of this server.  Start with:  sudo bash step3.sh
# Address afterwards:  https://<name of this server>/start/
# The page itself comes from GitHub (magixfly/-mojave-updates, start/index.html) and is fetched again every 10 minutes,
# so new links need no work on this server. It may hold links only: the web server forbids programs (scripts) on it.
# Nothing of the FPV set-up is changed. Take it back:  sudo cp /etc/caddy/Caddyfile.before-start /etc/caddy/Caddyfile && sudo systemctl reload caddy
set -euo pipefail
CF=${CF:-/etc/caddy/Caddyfile}; DIR=${DIR:-/var/www/mojave-start}; T=${MOJAVE_TEST:-}
SRC=${SRC:-https://raw.githubusercontent.com/magixfly/-mojave-updates/main/start/index.html}
step() { echo; echo "[$1/3] $2"; }
[ -n "$T" ] || [ "$(id -u)" = 0 ] || { echo "Please start it like this:  sudo bash $0"; exit 1; }
[ -s "$CF" ] || { echo "STOP: the web server is not set up yet (run the first setup)."; exit 1; }
grep -qE '^\s*driver\s+\S+' "$CF" || { echo "STOP: no driver login found in the web server settings."; exit 1; }
grep -q $'\t\t@video path' "$CF" || { echo "STOP: the web server settings look different than expected - nothing changed."; exit 1; }

step 1 "Folder for the page and the fetcher"
if [ -z "$T" ]; then id mojave-start >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin mojave-start; fi
mkdir -p "$DIR"; [ -n "$T" ] || { chown mojave-start: "$DIR"; chmod 755 "$DIR"; }
UPD=${UPD:-/usr/local/bin/mojave-start-update}
cat > "$UPD" <<EOF
#!/bin/bash
# fetch the start page from GitHub; keep the old one if the new one does not look right
set -euo pipefail
N=\$(mktemp -p "$DIR" .new.XXXXXX); trap 'rm -f "\$N"' EXIT
curl -fsSL -m 20 --max-filesize 300000 "$SRC?t=\$RANDOM\$RANDOM" -o "\$N"
head -c 200 "\$N" | grep -qi '<!DOCTYPE html' || { echo "not a web page"; exit 1; }
if grep -qiE '<script|javascript:|<iframe|<object|<embed' "\$N"; then echo "page holds a program - refused"; exit 1; fi
cmp -s "\$N" "$DIR/index.html" 2>/dev/null && exit 0
chmod 644 "\$N"; mv "\$N" "$DIR/index.html"; trap - EXIT; echo "start page updated"
EOF
chmod 755 "$UPD"
if [ -z "$T" ]; then
cat > /etc/systemd/system/mojave-start.service <<EOF
[Unit]
Description=Mojave start page: fetch from GitHub
After=network-online.target
[Service]
Type=oneshot
User=mojave-start
ExecStart=$UPD
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
ReadWritePaths=$DIR
EOF
cat > /etc/systemd/system/mojave-start.timer <<EOF
[Unit]
Description=Mojave start page: every 10 minutes
[Timer]
OnBootSec=1min
OnUnitActiveSec=10min
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload; systemctl enable -q --now mojave-start.timer
systemctl start mojave-start.service || true
else "$UPD" || true; fi
if [ ! -s "$DIR/index.html" ]; then
  printf '<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>Mojave</title><body style="font:16px system-ui;background:#0b0f14;color:#e6edf3;padding:24px"><h1>Mojave</h1><p>The start page could not be fetched yet. It is tried again every 10 minutes.</p><p><a style="color:#7dd3fc" href="/">FPV cockpit</a></p></body></html>\n' > "$DIR/index.html"
  chmod 644 "$DIR/index.html"; [ -n "$T" ] || chown mojave-start: "$DIR/index.html"
  echo "    note: GitHub did not answer - a short stand-in page is shown until the next try"
fi
echo "    ok: $(wc -c < "$DIR/index.html") bytes in $DIR/index.html"

step 2 "Web server: /start/ for the driver login"
if grep -q "@start path" "$CF"; then echo "    already there - nothing to change"; else
  cp "$CF" "$CF.before-start"
  CF="$CF" DIR="$DIR" python3 - <<'PY'
import os
p = os.environ["CF"]; d = os.environ["DIR"]; s = open(p).read()
blk = ("\t\tredir /start /start/ 302\n"
       "\t\t@start path /start/*\n"
       "\t\thandle @start {\n"
       "\t\t\t@start_guest expression `{http.auth.user.id} != \"driver\"`\n"
       "\t\t\trespond @start_guest \"Driver login needed\" 403\n"
       "\t\t\theader Content-Security-Policy \"default-src 'none'; style-src 'unsafe-inline'; img-src data:; base-uri 'none'; form-action 'none'\"\n"
       "\t\t\theader Cache-Control \"no-store\"\n"
       "\t\t\turi strip_prefix /start\n"
       "\t\t\troot * %s\n"
       "\t\t\tfile_server\n"
       "\t\t}\n") % d
i = s.index("\t\t@video path"); open(p, "w").write(s[:i] + blk + s[i:])
PY
  if ! caddy validate --adapter caddyfile --config "$CF" >/dev/null 2>/tmp/caddy.err; then
    echo "    STOP: the web server does not accept the change - taking it back:"; tail -2 /tmp/caddy.err
    cp "$CF.before-start" "$CF"; exit 1
  fi
  [ -n "$T" ] || systemctl reload caddy || systemctl restart caddy
  echo "    ok (the settings from before are kept in $CF.before-start)"
fi

step 3 "Check"
if [ -z "$T" ]; then
  NAME=$(awk '/^[^#[:space:]].*\{[[:space:]]*$/ {print $1; exit}' "$CF"); sleep 2
  C=$(curl -s -o /dev/null -m 8 -w '%{http_code}' --resolve "$NAME:443:127.0.0.1" "https://$NAME/start/" || true)
  M=$(curl -s -o /dev/null -m 8 -w '%{http_code}' --resolve "$NAME:443:127.0.0.1" "https://$NAME/" || true)
  echo "    start page without a password: $C (401 = asks for the login, as it should)"
  echo "    FPV page without a password:   $M (401 = unchanged)"
  systemctl is-active -q mojave-start.timer && echo "    fetcher: running every 10 minutes"
  echo; echo "=================================================================="
  echo " Done.  Start page:  https://$NAME/start/   (driver login)"
  echo "=================================================================="
fi
