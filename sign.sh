#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

# Optional local file for secrets; keep it out of git.
ENV_FILE="${WEB_EXT_ENV_FILE:-.env.signing}"
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  . "$ENV_FILE"
  set +a
fi

: "${WEB_EXT_API_KEY:?Set WEB_EXT_API_KEY to your AMO JWT issuer}"
: "${WEB_EXT_API_SECRET:?Set WEB_EXT_API_SECRET to your AMO JWT secret}"

ARTIFACTS_DIR="${ARTIFACTS_DIR:-web-ext-artifacts}"
mkdir -p "$ARTIFACTS_DIR"

# web-ext reads WEB_EXT_API_KEY / WEB_EXT_API_SECRET from the environment, so
# the credentials are not exposed on the command line.
npx --yes web-ext sign \
  --source-dir firefox \
  --artifacts-dir "$ARTIFACTS_DIR" \
  --channel unlisted \
  --ignore-files '.*' '*/.*' '*.DS_Store' '*/__MACOSX/*'
