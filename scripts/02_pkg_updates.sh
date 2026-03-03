#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "APT update posture"
command -v apt >/dev/null || { crit "apt not found"; exit 1; }

stamp_file="/var/lib/apt/periodic/update-success-stamp"
if [[ -f "$stamp_file" ]]; then
  kv apt_last_refresh "$(stat -c '%y' "$stamp_file")"
else
  warn "No apt refresh stamp found"
fi

upg_list="$(apt list --upgradable 2>/dev/null | sed '1d' || true)"
upg_count="$(printf '%s\n' "$upg_list" | sed '/^$/d' | wc -l | tr -d ' ')"
kv upgradable_packages "$upg_count"

sec_count="$(printf '%s\n' "$upg_list" | grep -Eic 'security|ubuntu.*-security|esm' || true)"
kv security_related_updates "$sec_count"

if [[ "$upg_count" -eq 0 ]]; then
  ok "No pending package upgrades"
else
  info "Top pending upgrades:"
  printf '%s\n' "$upg_list" | head -20
fi
