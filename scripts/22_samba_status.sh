#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Samba status (client/server quick check)"

info "Server daemons"
for s in smbd nmbd winbind; do
  st="$(systemctl is-active "$s" 2>/dev/null || true)"
  [[ -n "$st" ]] && kv "$s" "$st"
done

if [[ -f /etc/samba/smb.conf ]]; then
  ok "smb.conf found"
  shares="$(testparm -s 2>/dev/null | awk '/^\[/{print $1}' | tr -d '[]' | sed '/^global$/d' || true)"
  [[ -n "$shares" ]] && info "Configured shares:" && printf '%s\n' "$shares" || warn "No shares discovered via testparm"
else
  warn "No /etc/samba/smb.conf found"
fi

info "Client mounts (CIFS)"
findmnt -t cifs -o TARGET,SOURCE,FSTYPE,OPTIONS -rn 2>/dev/null || warn "No active CIFS mounts"

if command -v smbclient >/dev/null; then
  info "Local smbclient version"
  smbclient -V
else
  warn "smbclient not installed"
fi
