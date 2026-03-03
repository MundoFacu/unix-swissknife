#!/usr/bin/env python3
#Use with care - Made in Luxembourg - facundobarrera.me
import shlex
import subprocess
import sys

USE_COLOR = sys.stdout.isatty()
R = "\033[0m" if USE_COLOR else ""
G = "\033[32m" if USE_COLOR else ""
Y = "\033[33m" if USE_COLOR else ""
B = "\033[34m" if USE_COLOR else ""

expected = {
    "permitrootlogin": "no",
    "passwordauthentication": "no",
    "pubkeyauthentication": "yes",
    "x11forwarding": "no",
    "maxauthtries": "4",
    "permitemptypasswords": "no",
    "clientaliveinterval": "300",
    "clientalivecountmax": "2",
}

print(f"{B}[info]{R} Evaluating effective sshd config via sshd -T")
p = subprocess.run(shlex.split("sshd -T"), capture_output=True, text=True, check=False)
if p.returncode != 0:
    print("[ERR] run with privileges for `sshd -T`")
    raise SystemExit(1)

cfg = {}
for line in p.stdout.splitlines():
    k, _, v = line.partition(" ")
    cfg[k.strip()] = v.strip()

warns = 0
for k, v in expected.items():
    got = cfg.get(k, "<unset>")
    if got == v:
        print(f"{G}[OK]{R} {k}={got}")
    else:
        warns += 1
        print(f"{Y}[WARN]{R} {k} got={got} expected={v}")

print(f"{B}[info]{R} total_checks={len(expected)} warnings={warns}")
