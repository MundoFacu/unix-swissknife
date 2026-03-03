#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Cross-platform style sysinfo (Linux host)"
kv uname "$(uname -a)"
kv os_release "$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}")"
kv cpu_count "$(nproc 2>/dev/null || getconf _NPROCESSORS_ONLN || echo '?')"
kv mem_total_kb "$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
kv default_target "$(systemctl get-default 2>/dev/null || runlevel 2>/dev/null || echo '?')"

info "Network brief"
ip -br a
info "Top routes"
ip route | head -10
