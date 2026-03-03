#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/ui.sh
source "$DIR/lib/ui.sh"

headline "System identity and load"
kv host "$(hostname -f 2>/dev/null || hostname)"
kv kernel "$(uname -r)"
kv uptime "$(uptime -p 2>/dev/null || uptime)"
kv boot_time "$(uptime -s 2>/dev/null || echo unknown)"
kv users_logged "$(who | wc -l | tr -d ' ')"
kv load_1_5_15 "$(cut -d' ' -f1-3 /proc/loadavg)"

cpu_count="$(nproc 2>/dev/null || echo 1)"
load1="$(cut -d' ' -f1 /proc/loadavg)"
awk -v l="$load1" -v c="$cpu_count" 'BEGIN{if (l > c*1.2) exit 0; else exit 1}' && warn "1m load is high vs CPU count" || ok "Load is within normal range"
