#!/usr/bin/env python3
"""Neue C-20T-Firmware veroeffentlichen.
python3 c20t/publish.py VERSION pfad/zur/update.bin "Neuerung 1" "Neuerung 2" ...
Liegt neben der update.bin die Komplett-Datei (..._komplett_0x0.bin), wird auch die Installationsseite
c20t/install/ (GitHub Pages, ESP Web Tools) auf diese Version gebracht.
Legt firmware/C20T_HeadTracking_V<VERSION>.bin ab (alte .bin raus), schreibt manifest.json
mit Groesse, MD5 und den Neuerungen (neueste zuerst, alte bleiben in notes).
VERSION ist seit 4.30 zweiteilig: 4.30, 4.31, ..."""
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
# "ver" = the version (short numbers since 4.30). "fw" is read only by firmware up to 4.103, which must see every
# later version as newer than 4.103 although the numbers got shorter - so it gets 4.999.<last part of the version>.
m = {"fw": "4.999." + ver.split(".")[-1], "ver": ver, "file": "firmware/" + name, "size": len(data), "md5": hashlib.md5(data).hexdigest(),
     "notes": [{"v": ver, "t": "\n".join("• " + n for n in notes)}] + hist[:20]}
if "gimbal" in old: m["gimbal"] = old["gimbal"]   # newest firmware of the C-20T gimbal itself (kept by hand): {"fw":40,"date":"…","url":"…"}
json.dump(m, open(mp, "w"), ensure_ascii=False, indent=1, separators=(",", ":"))  # Geraet erwartet "key":"wert" ohne Leerzeichen
print(json.dumps(m, ensure_ascii=False, indent=1))
# Installationsseite (Erstinstallation per USB aus dem Browser)
full = src.replace("_update.bin", "_komplett_0x0.bin")
inst = os.path.join(here, "install")
if full != src and os.path.exists(full) and os.path.isdir(inst):
    shutil.copy(full, os.path.join(inst, "C20T_HeadTracking_V4_full.bin"))
    json.dump({"name": "C-20T Head Tracking", "version": ver, "new_install_prompt_erase": True,
               "builds": [{"chipFamily": "ESP32-S3", "parts": [{"path": "C20T_HeadTracking_V4_full.bin", "offset": 0}]}]},
              open(os.path.join(inst, "manifest.json"), "w"), indent=1)
    print("install page ->", ver)
