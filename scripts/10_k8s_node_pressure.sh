#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/ui.sh"

headline "Kubernetes node pressure report"
command -v kubectl >/dev/null || { crit "kubectl not found"; exit 1; }

kubectl get nodes -o "custom-columns=NODE:.metadata.name,READY:.status.conditions[?(@.type==\"Ready\")].status,DISK:.status.conditions[?(@.type==\"DiskPressure\")].status,MEM:.status.conditions[?(@.type==\"MemoryPressure\")].status,PID:.status.conditions[?(@.type==\"PIDPressure\")].status"

info "Node usage"
kubectl top nodes 2>/dev/null || warn "kubectl top unavailable (metrics-server missing?)"

pressure="$(kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{" "}{range .status.conditions[*]}{.type}:{.status}{" "}{end}{"\n"}{end}' | grep -E 'DiskPressure:True|MemoryPressure:True|PIDPressure:True' || true)"
[[ -n "$pressure" ]] && warn "Pressure signals detected" && printf '%s\n' "$pressure" || ok "No pressure signals detected"
