#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ROOT="$PWD"

TARGET="${1:-all}"

usage() {
  echo "Usage: ./build.sh [firefox|chrome|all]" >&2
  exit 2
}

case "$TARGET" in
  firefox|chrome|all) ;;
  -h|--help) usage ;;
  *) usage ;;
esac

for tool in zip unzip; do
  command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 1; }
done

check_js() {
  command -v node >/dev/null || return 0
  local file
  for file in "$1"/*.js; do
    node --check "$file"
  done
}

package() {
  local src="$1" out="$2"
  rm -f "$out"
  (cd "$src" && zip -qr -9 -X "$ROOT/$out" . \
    -x '.*' -x '*/.*' -x '*.DS_Store' -x '*/__MACOSX/*')

  unzip -Z1 "$out" | grep -qx 'manifest.json' \
    || { echo "$out: manifest.json is not at the archive root" >&2; exit 1; }
  unzip -tq "$out" >/dev/null

  printf '%-28s %s bytes\n' "$out" "$(wc -c < "$out")"
}

if [[ "$TARGET" == firefox || "$TARGET" == all ]]; then
  check_js firefox
  package firefox set-proxy-firefox.xpi
fi

if [[ "$TARGET" == chrome || "$TARGET" == all ]]; then
  check_js chrome
  package chrome set-proxy-chrome.zip
fi
