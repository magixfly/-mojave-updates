#!/usr/bin/env python3
"""Neue C-20T-Firmware veroeffentlichen.
python3 c20t/publish.py VERSION pfad/zur/update.bin "Neuerung 1" "Neuerung 2" ...
Legt firmware/C20T_HeadTracking_V<VERSION>.bin ab (alte .bin raus), schreibt manifest.json
mit Groesse, MD5 und den Neuerungen (neueste zuerst, alte bleiben in notes)."""
import hashlib, json, os, shutil, sys
here = os.path.dirname(os.path.abspath(__file__))
ver, src, notes = sys.argv[1], sys.argv[2], sys.argv[3:]
fw = os.path.join(here, "firmware"); os.makedirs(fw, exist_ok=True)
for f in os.listdir(fw):
    if f.endswith(".bin"): os.remove(os.path.join(fw, f))
name = f"C20T_HeadTracking_V{ver}.bin"; dst = os.path.join(fw, name); shutil.copy(src, dst)
data = open(dst, "rb").read()
mp = os.path.join(here, "manifest.json")
old = json.load(open(mp)) if os.path.exists(mp) else {"notes": []}
hist = [n for n in old.get("notes", []) if n["v"] != ver]
m = {"fw": ver, "file": "firmware/" + name, "size": len(data), "md5": hashlib.md5(data).hexdigest(),
     "notes": [{"v": ver, "t": "\n".join("• " + n for n in notes)}] + hist[:20]}
json.dump(m, open(mp, "w"), ensure_ascii=False, indent=1, separators=(",", ":"))  # Geraet erwartet "key":"wert" ohne Leerzeichen
print(json.dumps(m, ensure_ascii=False, indent=1))
