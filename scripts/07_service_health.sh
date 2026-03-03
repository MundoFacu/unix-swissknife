#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

[[ $# -gt 0 ]] || { echo "Usage: $0 svc1 svc2 ..."; exit 1; }
headline "Systemd service health"

for s in "$@"; do
  active="$(systemctl is-active "$s" 2>/dev/null || true)"
  failed="$(systemctl is-failed "$s" 2>/dev/null || true)"
  restarts="$(systemctl show "$s" -p NRestarts --value 2>/dev/null || echo '?')"
  substate="$(systemctl show "$s" -p SubState --value 2>/dev/null || echo '?')"
  if [[ "$active" == "active" ]]; then
    ok "$s active=$active substate=$substate restarts=$restarts"
  else
    warn "$s active=$active failed=$failed substate=$substate restarts=$restarts"
  fi
done
