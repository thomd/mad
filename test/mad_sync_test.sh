#!/usr/bin/env bash
set -euo pipefail

readonly ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly MAD="$ROOT_DIR/bin/mad"
readonly TEST_DIR="$(mktemp -d "$ROOT_DIR/.tmp-mad-sync.XXXXXX")"
readonly REMOTE="$TEST_DIR/remote.git"
readonly HOST_A="$TEST_DIR/host-a"
readonly HOST_B="$TEST_DIR/host-b"

cleanup() {
  rm -rf "$TEST_DIR"
}
trap cleanup EXIT

assert_contains() {
  local output=$1
  local expected=$2
  [[ "$output" == *"$expected"* ]] || {
    printf 'expected output to contain: %s\n%s\n' "$expected" "$output" >&2
    return 1
  }
}

commit_page() {
  local repository=$1
  local message=$2

  git -C "$repository" add page.md
  git -C "$repository" commit -m "$message" >/dev/null
}

git init --bare "$REMOTE" >/dev/null
git clone "$REMOTE" "$HOST_A" >/dev/null
git -C "$HOST_A" config user.email test@example.com
git -C "$HOST_A" config user.name "Mad Test"
git -C "$HOST_A" checkout -b main >/dev/null
printf '# Initial page\n' > "$HOST_A/page.md"
commit_page "$HOST_A" initial
git -C "$HOST_A" push -u origin main >/dev/null

git clone "$REMOTE" "$HOST_B" >/dev/null
git -C "$HOST_B" config user.email test@example.com
git -C "$HOST_B" config user.name "Mad Test"
mkdir "$HOST_B/pages"

printf '# Pulled page\n' > "$HOST_A/page.md"
commit_page "$HOST_A" pulled
git -C "$HOST_A" push >/dev/null
MAD_PATH="$HOST_B" "$MAD" sync >/dev/null
grep -q '# Pulled page' "$HOST_B/page.md"

output=$(MAD_PATH="$HOST_B:$HOST_B/pages" "$MAD" sync 2>&1)
[[ "$(printf '%s\n' "$output" | grep -c 'Syncing')" -eq 1 ]]

printf '# Local page\n' > "$HOST_B/page.md"
commit_page "$HOST_B" local
if output=$(printf 'n\n' | MAD_PATH="$HOST_B" "$MAD" sync 2>&1); then
  :
else
  printf '%s\n' "$output" >&2
  exit 1
fi
assert_contains "$output" "Skipped push"
[[ "$(git --git-dir="$REMOTE" rev-parse main)" == "$(git -C "$HOST_A" rev-parse main)" ]]

printf 'y\n' | MAD_PATH="$HOST_B" "$MAD" sync >/dev/null
git -C "$HOST_A" fetch origin >/dev/null
git -C "$HOST_A" merge --ff-only origin/main >/dev/null
[[ "$(git -C "$HOST_A" rev-parse origin/main)" == "$(git -C "$HOST_B" rev-parse HEAD)" ]]

printf '# Dirty page\n' > "$HOST_B/page.md"
if MAD_PATH="$HOST_B" "$MAD" sync >/dev/null 2>&1; then
  printf 'dirty working tree was not rejected\n' >&2
  exit 1
fi
printf '# Local page\n' > "$HOST_B/page.md"

printf '# Remote page\n' > "$HOST_A/page.md"
commit_page "$HOST_A" remote
git -C "$HOST_A" push >/dev/null
printf '# Diverged page\n' > "$HOST_B/page.md"
commit_page "$HOST_B" diverged
if output=$(MAD_PATH="$HOST_B" "$MAD" sync 2>&1); then
  printf 'diverged histories were not rejected\n' >&2
  exit 1
fi
assert_contains "$output" "has diverged"

mkdir "$TEST_DIR/not-a-repository"
if MAD_PATH="$TEST_DIR/not-a-repository" "$MAD" sync >/dev/null 2>&1; then
  printf 'non-Git path was not rejected\n' >&2
  exit 1
fi

printf 'mad sync tests passed\n'
