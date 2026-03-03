#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
TOPN="${1:-20}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "CPU-heavy processes"
kv top_n "$TOPN"
ps -eo pid,ppid,user,ni,stat,comm,%cpu,%mem,etime --sort=-%cpu | head -"$((TOPN+1))"

top_cpu="$(ps -eo %cpu --sort=-%cpu | sed -n '2p' | tr -d ' ')"
awk -v c="$top_cpu" 'BEGIN{exit !(c>90)}' && warn "Top process >90% CPU" || ok "No single process above 90% CPU"

info "Thread hotspots"
ps -eLo pid,tid,pcpu,pmem,comm --sort=-pcpu | head -15
