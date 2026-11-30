#timeout 300
echo "[10%] install tailscale"
curl -fsSL https://tailscale.com/install.sh | sh 2>&1 | tail -4
echo "[90%]"; systemctl enable --now tailscaled 2>&1 | tail -1
systemctl is-active tailscaled; tailscale version | head -1
systemctl is-active ssh
echo "[100%] done"
