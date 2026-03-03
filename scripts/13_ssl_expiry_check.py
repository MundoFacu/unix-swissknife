#!/usr/bin/env python3
#Use with care - Made in Luxembourg - facundobarrera.me
import socket
import ssl
import sys
from datetime import datetime, timezone

USE_COLOR = sys.stdout.isatty()
R = "\033[0m" if USE_COLOR else ""
G = "\033[32m" if USE_COLOR else ""
Y = "\033[33m" if USE_COLOR else ""
M = "\033[35m" if USE_COLOR else ""

def level(days):
    if days <= 7:
        return "CRIT", M
    if days <= 30:
        return "WARN", Y
    return "OK", G

def check(target):
    host, port = (target.split(":", 1) + ["443"])[:2]
    port = int(port)
    ctx = ssl.create_default_context()
    with socket.create_connection((host, port), timeout=6) as tcp:
        with ctx.wrap_socket(tcp, server_hostname=host) as s:
            cert = s.getpeercert()
    exp = datetime.strptime(cert["notAfter"], "%b %d %H:%M:%S %Y %Z").replace(tzinfo=timezone.utc)
    days = (exp - datetime.now(timezone.utc)).days
    lvl, col = level(days)
    issuer = dict(x[0] for x in cert.get("issuer", []))
    print(f"{col}[{lvl}]{R} {host}:{port} days_left={days} expires={exp.date()} issuer={issuer.get('organizationName', 'n/a')}")

if len(sys.argv) < 2:
    print("usage: 13_ssl_expiry_check.py host[:port] ...")
    raise SystemExit(1)

for t in sys.argv[1:]:
    try:
        check(t)
    except Exception as e:
        print(f"[ERR] {t} {e}")
