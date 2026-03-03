#!/usr/bin/env bash
#Use with care - Made in Luxembourg - facundobarrera.me
set -euo pipefail

if [[ -t 1 ]]; then
  R='\033[0m'; G='\033[32m'; Y='\033[33m'; B='\033[34m'
else
  R=''; G=''; Y=''; B=''
fi
log(){ printf '%b\n' "$1"; }

REPO_PATH="${1:-$(pwd)}"
REMOTE_URL="${2:-}"
BRANCH="${3:-main}"
MESSAGE="${4:-feat: update swiss-knife scripts}"

[[ -n "$REMOTE_URL" ]] || { log "Usage: $0 <repo_path> <remote_url> [branch] [message]"; exit 1; }
[[ -d "$REPO_PATH" ]] || { log "${Y}[warn]${R} repo path not found: $REPO_PATH"; exit 1; }

cd "$REPO_PATH"
log "${B}[info]${R} repo_path=$REPO_PATH branch=$BRANCH"
[[ -d .git ]] || git init

git add .
if git diff --cached --quiet; then
  log "${Y}[warn]${R} no staged changes to commit"
else
  git commit -m "$MESSAGE"
  log "${G}[ok]${R} commit created"
fi

git branch -M "$BRANCH"
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

git push -u origin "$BRANCH"
log "${G}[ok]${R} pushed $BRANCH to $REMOTE_URL"
