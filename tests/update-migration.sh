#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$root/install/lib/update.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
local_repo="$tmp/local"
new_repo="$tmp/new"
git init -q -b main "$local_repo"
git init -q -b main "$new_repo"
for repo in "$local_repo" "$new_repo"; do
  git -C "$repo" config user.name test
  git -C "$repo" config user.email test@example.invalid
done
printf 'old history\n' >"$local_repo/old.txt"
git -C "$local_repo" add old.txt
git -C "$local_repo" commit -qm 'old root'
old_commit="$(git -C "$local_repo" rev-parse HEAD)"
printf 'new history\n' >"$new_repo/VERSION"
git -C "$new_repo" add VERSION
git -C "$new_repo" commit -qm 'new root'
new_commit="$(git -C "$new_repo" rev-parse HEAD)"
git -C "$local_repo" fetch -q "$new_repo" "$new_commit"

printf 'user edit\n' >"$local_repo/user.conf"
printf 'untracked user file\n' >"$local_repo/private.conf"
git -C "$local_repo" add user.conf
printf 'migration log\n' >"$tmp/update.log"

preserve_and_reset_update "$local_repo" "$new_commit" migration "$tmp/update.log"

[[ "$(git -C "$local_repo" rev-parse HEAD)" == "$new_commit" ]]
[[ "$(git -C "$local_repo" rev-parse rice-before-update-migration)" == "$old_commit" ]]
[[ -f "$local_repo/VERSION" && ! -e "$local_repo/old.txt" ]]
stash_subject="$(git -C "$local_repo" stash list --format=%s)"
[[ "$stash_subject" == *"rice: your changes before the update of migration"* ]]
stash_ref='stash@{0}'
stash="$(git -C "$local_repo" stash show --include-untracked -p "$stash_ref")"
[[ "$stash" == *"user edit"* && "$stash" == *"untracked user file"* ]]
echo 'ok - unrelated history reset keeps the old branch and user files in a stash'
