#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Memory pressure snapshot"
info "free -h"
free -h

avail_kb="$(awk '/MemAvailable/ {print $2}' /proc/meminfo)"
total_kb="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
pct="$(awk -v a="$avail_kb" -v t="$total_kb" 'BEGIN{printf "%.1f", (a/t)*100}')"
kv mem_available_percent "$pct%"
awk -v p="$pct" 'BEGIN{exit !(p<10)}' && crit "Very low available memory" || ok "Available memory not critical"

info "vmstat (1s x 3)"
vmstat 1 3
info "Top RSS processes"
ps -eo pid,ppid,user,comm,%mem,rss,%cpu --sort=-rss | head -15
