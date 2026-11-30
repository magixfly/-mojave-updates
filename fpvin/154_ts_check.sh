#timeout 60
echo "tailscale: $(tailscale ip -4 2>&1 | head -1)"
tailscale status --json | python3 -c 'import sys,json;j=json.load(sys.stdin);print(j.get("BackendState"),(j.get("Self") or {}).get("DNSName"))'
systemctl is-enabled tailscaled
echo "[100%] done"
