#!/usr/bin/env python3
#Use with care - Made in Luxembourg - facundobarrera.me
import hashlib
import json
import os
import sys
from datetime import datetime

USE_COLOR = sys.stdout.isatty()
R = "\033[0m" if USE_COLOR else ""
B = "\033[34m" if USE_COLOR else ""
G = "\033[32m" if USE_COLOR else ""
Y = "\033[33m" if USE_COLOR else ""

mode = sys.argv[1] if len(sys.argv) > 1 else "snapshot"
base = sys.argv[2] if len(sys.argv) > 2 else "/var/tmp/etc_integrity.json"

print(f"{B}[info]{R} mode={mode} baseline={base}")

def scan():
    out = {}
    for root, _, files in os.walk("/etc"):
        for f in files:
            p = os.path.join(root, f)
            try:
                h = hashlib.sha256()
                with open(p, "rb") as fh:
                    for ch in iter(lambda: fh.read(65536), b""):
                        h.update(ch)
                out[p] = h.hexdigest()
            except Exception:
                continue
    return out

current = scan()
if mode == "snapshot":
    with open(base, "w", encoding="utf-8") as f:
        json.dump({"created": datetime.utcnow().isoformat() + "Z", "files": current}, f, indent=2, sort_keys=True)
    print(f"{G}[ok]{R} snapshot_saved={base} files={len(current)}")
else:
    old = json.load(open(base, encoding="utf-8")).get("files", {})
    add = sorted(set(current) - set(old))
    rem = sorted(set(old) - set(current))
    mod = sorted(p for p in current if p in old and current[p] != old[p])
    print(f"{Y}[warn]{R} added={len(add)} removed={len(rem)} modified={len(mod)}")
    for p in add[:20]:
        print(f"ADD {p}")
    for p in rem[:20]:
        print(f"DEL {p}")
    for p in mod[:40]:
        print(f"MOD {p}")
