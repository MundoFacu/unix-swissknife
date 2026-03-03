#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me

if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_DIM='\033[2m'
  C_BOLD='\033[1m'
  C_BLUE='\033[34m'
  C_GREEN='\033[32m'
  C_YELLOW='\033[33m'
  C_RED='\033[31m'
else
  C_RESET=''
  C_DIM=''
  C_BOLD=''
  C_BLUE=''
  C_GREEN=''
  C_YELLOW=''
  C_RED=''
fi

stamp() { date '+%Y-%m-%d %H:%M:%S %Z'; }
headline() { printf '\n%s[%s] %s%s\n' "$C_BOLD$C_BLUE" "$(stamp)" "$1" "$C_RESET"; }
info() { printf '%s[i]%s %s\n' "$C_BLUE" "$C_RESET" "$1"; }
ok() { printf '%s[ok]%s %s\n' "$C_GREEN" "$C_RESET" "$1"; }
warn() { printf '%s[warn]%s %s\n' "$C_YELLOW" "$C_RESET" "$1"; }
crit() { printf '%s[crit]%s %s\n' "$C_RED" "$C_RESET" "$1"; }
kv() { printf '%s%-28s%s %s\n' "$C_DIM" "$1" "$C_RESET" "$2"; }
