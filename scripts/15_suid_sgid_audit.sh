#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
BASELINE="${1:-/var/tmp/suid_sgid.baseline}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "SUID/SGID drift audit"
kv baseline "$BASELINE"

TMP="$(mktemp)"
find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -printf '%m %u %g %p\n' 2>/dev/null | sort > "$TMP"
kv current_entries "$(wc -l < "$TMP" | tr -d ' ')"

if [[ -f "$BASELINE" ]]; then
  added="$(comm -13 "$BASELINE" "$TMP" || true)"
  removed="$(comm -23 "$BASELINE" "$TMP" || true)"
  [[ -n "$added" ]] && warn "Added privileged binaries:" && printf '%s\n' "$added" || ok "No new SUID/SGID binaries"
  [[ -n "$removed" ]] && info "Removed since baseline:" && printf '%s\n' "$removed" || true
else
  warn "No baseline found; creating first baseline"
fi

cp "$TMP" "$BASELINE"
rm -f "$TMP"
