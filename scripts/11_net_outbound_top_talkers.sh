#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
STATE="${1:-established}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Outbound TCP talkers"
kv state "$STATE"
command -v ss >/dev/null || { crit "ss not found"; exit 1; }

count="$(ss -tn state "$STATE" | awk 'NR>1{c++} END{print c+0}')"
kv total_connections "$count"

ss -tn state "$STATE" | awk 'NR>1{print $5}' \
| sed -E 's/^\[?([0-9a-fA-F\.:]+)\]?:([0-9]+)$/\1:\2/' \
| sort | uniq -c | sort -nr | head -30
