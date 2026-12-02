#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v gh >/dev/null || { echo 'Install GitHub CLI (gh) first.' >&2; exit 1; }
gh auth status
if [ ! -d .git ]; then git init -b main; fi
if git remote get-url origin >/dev/null 2>&1; then echo 'origin already exists; refusing to overwrite.' >&2; exit 1; fi
git add .
git commit -m 'Initial independent Rebocap V2.4 alpha implementation'
gh repo create "${1:-rebocap-quick-mount-v2}" --public --source=. --remote=origin --push --description 'Unofficial parametric Rebocap quick mount and TPU bands'
