#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "NFS status (client/server quick check)"

info "Kernel NFS modules"
lsmod | grep -E '^nfs|sunrpc|lockd' || warn "No NFS-related modules currently loaded"

info "Client mounts"
client_mounts="$(findmnt -t nfs,nfs4 -o TARGET,SOURCE,FSTYPE,OPTIONS -rn 2>/dev/null || true)"
if [[ -n "$client_mounts" ]]; then
  ok "NFS mounts detected"
  printf '%s\n' "$client_mounts"
else
  warn "No active NFS mounts found"
fi

info "Server exports"
if command -v exportfs >/dev/null; then
  exports="$(exportfs -v 2>/dev/null || true)"
  [[ -n "$exports" ]] && ok "NFS exports configured" && printf '%s\n' "$exports" || warn "No NFS exports listed"
else
  warn "exportfs not found (install nfs-kernel-server for server role checks)"
fi

info "Relevant services"
for s in nfs-server nfs-kernel-server rpcbind; do
  state="$(systemctl is-active "$s" 2>/dev/null || true)"
  [[ -n "$state" ]] && kv "$s" "$state"
done
