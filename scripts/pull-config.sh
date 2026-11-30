#!/bin/bash
# The canonical config pull. Every client's bootstrap downloads and runs this file, so fixes land here only.
#
# Usage:  pull-config.sh [main|prod]
#   Environment: the argument; else the checked-out branch when it is main or prod; else main.
# Env:    GITHUB_TOKEN (required, read access to this repo) · GITHUB_ORG · PLATFORM_REPO
# Writes: amplify_outputs.json, api-errors.json, src/schema-types/ (all gitignored in every client)
#
# WARNING: `backend-config/<env>/` is a contract with the backend's scripts/ci/publish-platform-config.sh;
# change both together.
set -euo pipefail

if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

# The only place this repo writes the GitHub organization. A fork changes this default.
GITHUB_ORG="${GITHUB_ORG:-sampleco}"
PLATFORM_REPO="${PLATFORM_REPO:-platform-config}"
API_ROOT="https://api.github.com/repos/${GITHUB_ORG}/${PLATFORM_REPO}/contents"
SCHEMA_TYPES_DIR="src/schema-types"

current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
if [ -n "${1:-}" ]; then
  ENVIRONMENT_NAME="$1"
  reason="asked for"
elif [ "$current_branch" = "main" ] || [ "$current_branch" = "prod" ]; then
  ENVIRONMENT_NAME="$current_branch"
  reason="the checked-out branch"
else
  ENVIRONMENT_NAME="main"
  reason="the default; branch '${current_branch:-none}' is not an environment"
fi

if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "❌ GITHUB_TOKEN not set. Add it to .env or export it; it needs read access to ${GITHUB_ORG}/${PLATFORM_REPO}."
  exit 1
fi

if [ "$ENVIRONMENT_NAME" != "main" ] && [ "$ENVIRONMENT_NAME" != "prod" ]; then
  echo "❌ Environment must be 'main' or 'prod', got: $ENVIRONMENT_NAME"
  exit 1
fi

fetch_file() {
  local remote_path="$1"
  local local_path="$2"
  local status

  mkdir -p "$(dirname "$local_path")"
  status=$(curl -sS -w '%{http_code}' -o "$local_path.tmp" \
    -H "Authorization: token ${GITHUB_TOKEN}" \
    -H "Accept: application/vnd.github.v3.raw" \
    "${API_ROOT}/${remote_path}" || echo "000")

  if [ "$status" != "200" ]; then
    rm -f "$local_path.tmp"
    echo "❌ Fetch failed (HTTP $status): $remote_path"
    case "$status" in
      401 | 403) echo "   The token is invalid, expired, or lacks read access." ;;
      404) echo "   Not found. Has the backend deployed '$ENVIRONMENT_NAME' yet?" ;;
      000) echo "   No response; check the network." ;;
    esac
    return 1
  fi

  mv "$local_path.tmp" "$local_path"
}

# Every .ts file under a remote folder, subfolders included, as paths relative to it.
list_remote_files() {
  local listing
  listing=$(curl -sS --fail -H "Authorization: token ${GITHUB_TOKEN}" "${API_ROOT}/$1") || {
    echo "❌ Could not list $1" >&2
    return 1
  }
  node -e '
    for (const entry of JSON.parse(process.argv[1])) {
      console.log(`${entry.type} ${entry.name}`)
    }' "$listing" | while read -r kind name; do
    if [ "$kind" = "dir" ]; then
      list_remote_files "$1/$name" | sed "s|^|$name/|"
    elif [[ "$name" == *.ts ]]; then
      echo "$name"
    fi
  done
}

echo "🧩 Pulling '$ENVIRONMENT_NAME' config ($reason) from ${GITHUB_ORG}/${PLATFORM_REPO}..."

REMOTE_BASE="backend-config/${ENVIRONMENT_NAME}"
fetch_file "${REMOTE_BASE}/amplify_outputs.json" "amplify_outputs.json"
fetch_file "${REMOTE_BASE}/api-errors.json" "api-errors.json"

schema_files=$(list_remote_files "${REMOTE_BASE}/schema-types")
rm -rf "$SCHEMA_TYPES_DIR"
for file in $schema_files; do
  fetch_file "${REMOTE_BASE}/schema-types/${file}" "${SCHEMA_TYPES_DIR}/${file}"
done

# resource.ts imports models/ and operations/; without them `Schema` degrades to an index signature and every
# client type-checks anything.
for required in client-schema.ts models operations; do
  if [ -z "$(find "${SCHEMA_TYPES_DIR}/${required}" -name '*.ts' 2>/dev/null)" ]; then
    echo "❌ ${SCHEMA_TYPES_DIR}/${required} is missing after the pull. Re-run the backend deploy."
    exit 1
  fi
done

echo "✅ Pulled '$ENVIRONMENT_NAME': amplify_outputs.json, api-errors.json, ${SCHEMA_TYPES_DIR}/ ($(echo "$schema_files" | wc -l | tr -d ' ') files)"
