#!/usr/bin/env python3
"""Puts a model online for the C-20T Head Tracking page (section Model -> Show the models on GitHub).
Usage: add_model.py "Name" source.txt ["note"]
source.txt = a config download of an ESP32 (or a profile). Only the model settings are taken over:
everything that belongs to one device - Wi-Fi names and passwords, network name, OTA password, pins,
LED, board - is left out, so no secret can end up in this public repo."""
import json, os, re, sys
DEV = {"BOARD", "WIFI_SSID", "WIFI_PASS", "HOME_SSID", "HOME_PASS", "PHONE_SSID", "PHONE_PASS", "HOSTNAME", "OTA_PASS",
       "AP_PORTAL", "WIFI_OFF_MIN", "WIFI_TX_DBM", "AP_ON", "PROFILE", "LED_ORDER", "UPDATE_AUTO", "AP_OFF_WHEN_HOME"}
def clean(text):
    out = []
    for line in text.splitlines():
        m = re.match(r"^([A-Z][A-Z0-9_]*)=(.*)$", line.strip())
        if not m: continue
        k = m.group(1)
        if k in DEV or k.startswith("PIN_") or any(w in k for w in ("PASS", "SSID", "HOST", "TOKEN", "KEY")): continue
        out.append(k + "=" + m.group(2).strip())
    return out
def out_of(lines):
    d = dict(l.split("=", 1) for l in lines)
    if d.get("OUTPUT", "0") != "1": return "C-20T gimbal"
    pan, tilt = d.get("SERVO_PAN_ON", "1") == "1", d.get("SERVO_TILT_ON", "1") == "1"
    return "2 servos (pan + tilt)" if pan and tilt else "1 servo (pan)" if pan else "1 servo (tilt)" if tilt else "servos"
def main():
    name, src = sys.argv[1], sys.argv[2]; note = sys.argv[3] if len(sys.argv) > 3 else ""
    here = os.path.dirname(os.path.abspath(__file__))
    text = open(src, encoding="utf-8").read()
    if "#=== CONFIG ===" in text: text = text.split("#=== CONFIG ===", 1)[1].split("#=== ", 1)[0]   # full backup: only the active settings
    lines = clean(text)
    if len(lines) < 10 or not any(l.startswith("GAIN=") for l in lines): sys.exit("not a config file")
    fn = re.sub(r"[^A-Za-z0-9_-]+", "_", name).strip("_") + ".txt"
    open(os.path.join(here, fn), "w", encoding="utf-8").write("# C-20T Head Tracking - model \"%s\" (no Wi-Fi or device settings)\n" % name + "\n".join(lines) + "\n")
    ip = os.path.join(here, "index.json")
    idx = json.load(open(ip)) if os.path.exists(ip) else {"models": []}
    idx["models"] = [m for m in idx["models"] if m["name"] != name] + [{"name": name, "file": fn, "out": out_of(lines), "note": note}]
    idx["models"].sort(key=lambda m: m["name"].lower())
    json.dump(idx, open(ip, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("model online:", name, "->", fn, len(lines), "values")
main()
