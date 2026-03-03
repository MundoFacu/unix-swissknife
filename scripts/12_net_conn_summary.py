#!/usr/bin/env python3
#Use with care - Made in Luxembourg - facundobarrera.me
import collections
import socket
import subprocess
import sys

USE_COLOR = sys.stdout.isatty()
R = "\033[0m" if USE_COLOR else ""
B = "\033[34m" if USE_COLOR else ""
G = "\033[32m" if USE_COLOR else ""
Y = "\033[33m" if USE_COLOR else ""

print(f"{B}[info]{R} Summarizing established connections")
p = subprocess.run(["ss", "-tun", "state", "established"], capture_output=True, text=True, check=False)
if p.returncode != 0:
    print(f"{Y}[warn]{R} ss command failed")
    raise SystemExit(1)

lines = p.stdout.splitlines()[1:]
by_proto = collections.Counter()
by_ip = collections.Counter()
for ln in lines:
    cols = ln.split()
    if len(cols) < 6:
        continue
    by_proto[cols[0].lower()] += 1
    host = cols[5].rsplit(":", 1)[0].strip("[]")
    by_ip[host] += 1

print(f"{G}[ok]{R} total_established={sum(by_proto.values())}")
print("protocol summary:", dict(by_proto))
print("top remotes:")
for ip, n in by_ip.most_common(25):
    try:
        name = socket.gethostbyaddr(ip)[0]
    except Exception:
        name = "-"
    print(f"{n:4d}  {ip:39s} {name}")
