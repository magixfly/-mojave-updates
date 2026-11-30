#timeout 120
# Tailscale login without keyboard: start 'tailscale up', put the login link on a page that only the home network can open
# (port 8090 on the Wi-Fi address, ends after 20 min). The link is never written to this log (public repo).
IP=$(ip -4 -o addr show wlan0 | awk '{print $4}' | cut -d/ -f1); [ -z "$IP" ] && IP=$(ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1)
rm -f /run/ts-up.log
systemd-run --unit=fpv-ts-up --collect bash -c 'tailscale up --timeout=1200s > /run/ts-up.log 2>&1'
for i in $(seq 1 30); do grep -qo 'https://login.tailscale.com/[^ ]*' /run/ts-up.log 2>/dev/null && break; sleep 1; done
if grep -qo 'https://login.tailscale.com/[^ ]*' /run/ts-up.log; then echo "login link ready (not shown here)"; else echo "no login link - state: $(tailscale status 2>&1 | head -2)"; fi
cat > /run/ts-page.py <<'PY'
import http.server, re, subprocess, sys
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        t = open("/run/ts-up.log").read() if __import__("os").path.exists("/run/ts-up.log") else ""
        m = re.search(r"https://login\.tailscale\.com/\S+", t)
        ip = subprocess.run(["tailscale", "ip", "-4"], capture_output=True, text=True).stdout.strip()
        body = ("<h2>Tailscale is connected: %s</h2>" % ip) if ip else (('<h2><a href="%s" target="_blank">Click here to log in to Tailscale</a></h2><p>Log in, then reload this page.</p>' % m.group(0)) if m else "<h2>Waiting for the login link - reload in a few seconds</h2>")
        b = ("<html><body style='font:20px sans-serif;padding:40px'><h1>mojave-fpv</h1>%s</body></html>" % body).encode()
        self.send_response(200); self.send_header("Content-Type", "text/html"); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
http.server.HTTPServer((sys.argv[1], 8090), H).serve_forever()
PY
systemd-run --unit=fpv-ts-page --collect --property=RuntimeMaxSec=1200 python3 /run/ts-page.py "$IP"
sleep 2; echo "page: http://$IP:8090  (home network only, 20 minutes)"
curl -s -m 3 -o /dev/null -w "page answers: %{http_code}\n" "http://$IP:8090/"
echo "[100%] done"
