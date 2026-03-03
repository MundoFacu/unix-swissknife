#!/usr/bin/env python3
#Use with care - Made in Luxembourg - facundobarrera.me
import collections
import re
import subprocess
import sys

USE_COLOR = sys.stdout.isatty()
C = {
    "r": "\033[0m" if USE_COLOR else "",
    "b": "\033[34m" if USE_COLOR else "",
    "g": "\033[32m" if USE_COLOR else "",
    "y": "\033[33m" if USE_COLOR else "",
}

def tag(level, msg):
    color = {"info": C["b"], "ok": C["g"], "warn": C["y"]}.get(level, "")
    print(f"{color}[{level}]{C['r']} {msg}")

hours = int(sys.argv[1]) if len(sys.argv) > 1 else 6
tag("info", f"Analyzing journal errors for last {hours}h")

cmd = ["journalctl", "--since", f"-{hours} hour", "-p", "err..alert", "--no-pager"]
out = subprocess.run(cmd, capture_output=True, text=True, check=False).stdout.splitlines()

fingerprints = collections.Counter()
for line in out:
    s = re.sub(r"\b\d+\b", "<n>", line)
    s = re.sub(r"([0-9a-f]{8,}|[A-F0-9]{8,})", "<hex>", s)
    s = re.sub(r"\s+", " ", s).strip()
    if s:
        fingerprints[s[:160]] += 1

if not fingerprints:
    tag("ok", "No error fingerprints found")
    raise SystemExit(0)

tag("warn", f"Distinct fingerprints: {len(fingerprints)}")
for msg, cnt in fingerprints.most_common(30):
    print(f"{cnt:4d}  {msg}")
