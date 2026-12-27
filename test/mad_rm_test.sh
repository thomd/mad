#!/usr/bin/env bash
set -euo pipefail

readonly ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly MAD="$ROOT_DIR/bin/mad"
readonly TEST_DIR="$(mktemp -d "$ROOT_DIR/.tmp-mad-rm.XXXXXX")"
readonly REPOSITORY="$TEST_DIR/pages"

cleanup() {
  rm -rf "$TEST_DIR"
}
trap cleanup EXIT

git init "$REPOSITORY" >/dev/null
git -C "$REPOSITORY" config user.email test@example.com
git -C "$REPOSITORY" config user.name "Mad Test"
printf '# Test page\n' > "$REPOSITORY/page.md"
git -C "$REPOSITORY" add page.md
git -C "$REPOSITORY" commit -m initial >/dev/null

if output=$(printf 'n\n' | MAD_PATH="$REPOSITORY" "$MAD" rm page 2>&1); then
  :
else
  printf '%s\n' "$output" >&2
  exit 1
fi
[[ -f "$REPOSITORY/page.md" ]]
[[ "$output" == *"Deletion cancelled"* ]]

printf 'y\n' | MAD_PATH="$REPOSITORY" "$MAD" rm page >/dev/null
[[ ! -e "$REPOSITORY/page.md" ]]
[[ "$(git -C "$REPOSITORY" log -1 --format=%s)" == "remove page" ]]

printf '# Forced page\n' > "$REPOSITORY/page.md"
git -C "$REPOSITORY" add page.md
git -C "$REPOSITORY" commit -m recreate >/dev/null
MAD_PATH="$REPOSITORY" "$MAD" rm --force page >/dev/null
[[ ! -e "$REPOSITORY/page.md" ]]
[[ "$(git -C "$REPOSITORY" log -1 --format=%s)" == "remove page" ]]

if MAD_PATH="$REPOSITORY" "$MAD" rm missing >/dev/null 2>&1; then
  printf 'missing page was not rejected\n' >&2
  exit 1
fi

printf 'mad rm tests passed\n'
