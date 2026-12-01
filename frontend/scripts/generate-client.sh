#! /usr/bin/env bash

set -e
set -x

cd "$(dirname "$0")/../.."
schema_path=frontend/apps/web/openapi.json
schema_tmp=$(mktemp "${schema_path}.XXXXXX")
trap 'rm -f "$schema_tmp"' EXIT
FASTAPI_ENV=development uv run --locked --directory backend python -c "import app.main; import json; print(json.dumps(app.main.app.openapi()))" > "$schema_tmp"
mv -f "$schema_tmp" "$schema_path"
pnpm --dir frontend --filter frontend run generate-client
pnpm --dir frontend --filter frontend run lint
