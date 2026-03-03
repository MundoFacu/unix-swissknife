#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"
TS="$(date +%Y%m%d_%H%M%S)"
OUT="/tmp/audit_bundle_${TS}"
mkdir -p "$OUT"

headline "Building quick audit bundle"
kv output_dir "$OUT"

run() {
  local name="$1"; shift
  info "Running $name"
  "$@" > "$OUT/$name.txt" 2>&1 || warn "$name exited non-zero"
}

run 01_sys "$DIR/01_sys_uptime_load.sh"
run 02_pkg "$DIR/02_pkg_updates.sh"
run 04_mem "$DIR/04_mem_pressure.sh"
run 11_egress "$DIR/11_net_outbound_top_talkers.sh"
run 14_ww "$DIR/14_world_writable_audit.sh" /
run 15_suid "$DIR/15_suid_sgid_audit.sh"
run 21_nfs "$DIR/21_nfs_status.sh"
run 22_samba "$DIR/22_samba_status.sh"
run 23_kernel_tune "$DIR/23_kernel_tuning_suggestions.sh"

tar -czf "${OUT}.tar.gz" -C /tmp "$(basename "$OUT")"
ok "Bundle ready: ${OUT}.tar.gz"
