#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
ROOT="${1:-/}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "World-writable audit"
kv root "$ROOT"

tmp_files="$(mktemp)"
tmp_dirs="$(mktemp)"
find "$ROOT" -xdev \( -path /proc -o -path /sys -o -path /run -o -path /snap \) -prune -o -type f -perm -0002 -printf '%m %u %g %p\n' > "$tmp_files" 2>/dev/null || true
find "$ROOT" -xdev \( -path /proc -o -path /sys -o -path /run -o -path /snap \) -prune -o -type d -perm -0002 ! -perm -1000 -printf '%m %u %g %p\n' > "$tmp_dirs" 2>/dev/null || true

fcount="$(wc -l < "$tmp_files" | tr -d ' ')"
dcount="$(wc -l < "$tmp_dirs" | tr -d ' ')"
kv world_writable_files "$fcount"
kv unsafe_world_writable_dirs "$dcount"

[[ "$fcount" -gt 0 ]] && warn "Review top 100 world-writable files" && head -100 "$tmp_files" || ok "No world-writable files found"
[[ "$dcount" -gt 0 ]] && warn "Review world-writable dirs without sticky bit" && head -100 "$tmp_dirs" || ok "No unsafe world-writable dirs found"
rm -f "$tmp_files" "$tmp_dirs"
