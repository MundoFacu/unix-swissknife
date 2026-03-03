#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
NS="${1:-default}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Kubernetes pod report"
kv namespace "$NS"
command -v kubectl >/dev/null || { crit "kubectl not found"; exit 1; }

kubectl get pods -n "$NS" -o wide

info "Non-ready / non-running pods"
nonready="$(kubectl get pods -n "$NS" --no-headers | awk '{split($2,a,"/"); if($3!="Running" || a[1]!=a[2]) print}' || true)"
if [[ -n "$nonready" ]]; then
  warn "Found pods needing attention"
  printf '%s\n' "$nonready"
else
  ok "All pods appear ready and running"
fi

info "Restart leaderboard"
kubectl get pods -n "$NS" -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{range .status.containerStatuses[*]}{.restartCount}{" "}{end}{"\n"}{end}' \
| awk '{s=0;for(i=2;i<=NF;i++)s+=$i;print s"\t"$1}' | sort -nr | head -15
