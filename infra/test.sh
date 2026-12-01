#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "$0")/.." && pwd)
infra_dir="$repo_root/infra"
project="fastapi-test-$$"
compose=(docker compose --project-directory "$repo_root" --env-file "$infra_dir/.env"
    -f "$infra_dir/compose.yml" --project-name "$project")

if [[ ${1:-} == --keep-running ]]; then
    shift
    printf 'Test database project: %s\n' "$project"
    printf 'Cleanup: docker compose --project-directory %q --env-file %q -f %q -p %q down -v\n' \
        "$repo_root" "$infra_dir/.env" "$infra_dir/compose.yml" "$project"
else
    trap '"${compose[@]}" down --volumes --remove-orphans' EXIT
fi

"${compose[@]}" run --build --rm -T -e FASTAPI_ENV=development backend bash -ec \
    'bash scripts/prestart.sh && bash scripts/test.sh "$@"' bash "$@"
