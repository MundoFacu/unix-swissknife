#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Kernel performance tuning suggestions (read-only)"

read_sysctl() { sysctl -n "$1" 2>/dev/null || echo "n/a"; }

swappiness="$(read_sysctl vm.swappiness)"
dirty_ratio="$(read_sysctl vm.dirty_ratio)"
dirty_bg="$(read_sysctl vm.dirty_background_ratio)"
max_map="$(read_sysctl vm.max_map_count)"
keepalive="$(read_sysctl net.ipv4.tcp_keepalive_time)"
backlog="$(read_sysctl net.core.somaxconn)"

kv vm.swappiness "$swappiness"
kv vm.dirty_ratio "$dirty_ratio"
kv vm.dirty_background_ratio "$dirty_bg"
kv vm.max_map_count "$max_map"
kv net.ipv4.tcp_keepalive_time "$keepalive"
kv net.core.somaxconn "$backlog"

echo
info "Suggestions (validate against workload before changing):"
[[ "$swappiness" != "n/a" ]] && {
  if (( swappiness > 60 )); then warn "vm.swappiness is high; consider 10-30 for latency-sensitive servers"; else ok "vm.swappiness looks reasonable"; fi
}
[[ "$dirty_ratio" != "n/a" ]] && (( dirty_ratio > 25 )) && warn "High vm.dirty_ratio can increase writeback stalls"
[[ "$backlog" != "n/a" ]] && (( backlog < 1024 )) && warn "Low somaxconn may throttle high-connection services"

cpu_governors="$(cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor 2>/dev/null | sort -u | tr '\n' ' ' || true)"
[[ -n "$cpu_governors" ]] && kv cpu_governors "$cpu_governors"

ok "No changes applied; this script is advisory only"
