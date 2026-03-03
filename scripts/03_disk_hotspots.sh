#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
TARGET="${1:-/}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Disk utilization and growth hotspots"
kv target "$TARGET"

info "Filesystem usage (>=70% highlighted by listing):"
df -hP "$TARGET" | awk 'NR==1 || $5+0>=70'
info "Inode usage (>=70%):"
df -iP "$TARGET" | awk 'NR==1 || $5+0>=70'

dir_warn="$(df -P "$TARGET" | awk 'NR==2{gsub("%","",$5); print ($5>=85)?1:0}')"
[[ "$dir_warn" -eq 1 ]] && warn "Filesystem usage is >=85%" || ok "Filesystem usage below 85%"

info "Largest directories (depth=2):"
du -x -h --max-depth=2 "$TARGET" 2>/dev/null | sort -h | tail -20
