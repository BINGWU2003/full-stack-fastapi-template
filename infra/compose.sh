#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "$0")/.." && pwd)
infra_dir="$repo_root/infra"
overlay=compose.override.yml

if [[ ${1:-} == --prod ]]; then
    overlay=compose.deploy.yml
    shift
fi

exec docker compose --project-directory "$repo_root" --env-file "$infra_dir/.env" \
    -f "$infra_dir/compose.yml" -f "$infra_dir/$overlay" "$@"
