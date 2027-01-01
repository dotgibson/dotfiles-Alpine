#!/usr/bin/env bash
# test/check-flavors.sh — which systems bootstrap.sh accepts, and which scheduler it declares.
# ──────────────────────────────────────────────────────────────────────────────
# Alpine, and systems built from it such as Nura (postmarketOS until 26.12), some of which
# boot systemd. This holds three things:
#   1. the guard reads ID and ID_LIKE: the family in, strangers out;
#   2. the OpenRC and systemd declarations differ in the scheduler keys and nothing else;
#   3. bootstrap.sh's own hook, run for real into a throwaway HOME, links the right one.
# The guard and the hook are lifted out of bootstrap.sh, so the shipped lines are what runs.
# test/nura/ installs on a real Nura; this one runs anywhere in a second.
# Exit codes: 0 pass · 1 a file is missing · 2 a finding
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

OPENRC=os/alpine.capabilities
SYSTEMD=os/alpine.systemd.capabilities
fails=0
bad() {
  printf '  ✗ %s\n' "$*" >&2
  fails=$((fails + 1))
}
ok() { printf '  ✓ %s\n' "$*"; }

for f in "$OPENRC" "$SYSTEMD"; do
  [[ -r "$f" ]] || {
    bad "not readable: $f"
    exit 1
  }
done

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
sed -n '/^bootstrap_guard() {$/,/^}$/p' bootstrap.sh >"$tmp/guard.sh"
sed -n '/^IS_SYSTEMD=0$/,/^if .*BOOTSTRAP_SYSTEMD_MARKER/p; /^bootstrap_wire_pre_loader() {$/,/^}$/p' \
  bootstrap.sh >"$tmp/hook.sh"
[[ -s "$tmp/guard.sh" && -s "$tmp/hook.sh" ]] || {
  bad "could not find bootstrap_guard or bootstrap_wire_pre_loader in bootstrap.sh"
  exit 2
}

echo ":: the guard"
# guard_says <in|out> <label> <os-release line>…
guard_says() {
  local want="$1" label="$2" got=in
  shift 2
  printf '%s\n' "$@" >"$tmp/os-release"
  # shellcheck disable=SC2016  # expanded by the child shell
  BOOTSTRAP_OS_RELEASE="$tmp/os-release" bash -c 'set -eu; . "$1"; bootstrap_guard' _ "$tmp/guard.sh" \
    >/dev/null 2>&1 || got=out
  if [[ "$got" == "$want" ]]; then ok "$label: $want"; else bad "$label: $got, expected $want"; fi
}
guard_says in "Alpine" 'NAME="Alpine Linux"' 'ID=alpine'
guard_says in "postmarketOS 26.06" 'ID="postmarketos"' 'ID_LIKE="alpine"'
guard_says in "Nura 26.12" 'ID="nura"' 'ID_LIKE="alpine"'
guard_says in "two parents" 'ID=other' 'ID_LIKE="other alpine"'
guard_says out "Debian" 'ID=debian' 'HOME_URL="https://www.debian.org/"'
guard_says out "a name that only contains the word" 'ID=notalpine' 'ID_LIKE="alpinelike"'
guard_says out "alpine in another field" 'ID=void' 'VARIANT_ID=alpine' 'PRETTY_NAME="not alpine"'

# The assignments of a declaration, minus the scheduler keys, sorted.
shared_keys() { grep -vE '^[[:space:]]*(#|$)' "$1" | grep -vE '^SCHEDULER(_UNIT_DIR)?=' | LC_ALL=C sort; }

echo ":: the two declarations"
if d="$(diff <(shared_keys "$OPENRC") <(shared_keys "$SYSTEMD"))"; then
  ok "identical apart from the scheduler"
else
  bad "$OPENRC and $SYSTEMD differ in more than the scheduler (edit both):"
  printf '%s\n' "$d" >&2
fi
if grep -qx 'SCHEDULER=cron' "$OPENRC"; then ok "OpenRC: cron"; else bad "$OPENRC must declare SCHEDULER=cron"; fi
if grep -qx 'SCHEDULER=systemd' "$SYSTEMD" && grep -q '^SCHEDULER_UNIT_DIR=.' "$SYSTEMD"; then
  ok "systemd: a user timer"
else
  bad "$SYSTEMD must declare SCHEDULER=systemd and a SCHEDULER_UNIT_DIR"
fi

echo ":: bootstrap.sh links the one that matches the running init"
mkdir "$tmp/marker"
# links_for <name> <marker> <expected file>
links_for() {
  local home="$tmp/$1" got
  mkdir -p "$home"
  # shellcheck disable=SC2016  # expanded by the child shell
  if ! env HOME="$home" DOTFILES="$PWD" CONFIG="$home/.config" \
    BOOTSTRAP_SYSTEMD_MARKER="$2" HOOK="$tmp/hook.sh" bash -c '
      set -euo pipefail
      . core/lib/bootstrap-lib.sh
      . "$HOOK"
      blib_link_os_layer "$DOTFILES" "$CONFIG" alpine
      bootstrap_wire_pre_loader' >"$tmp/$1.log" 2>&1; then
    bad "$1: the bootstrap hook failed:"
    tail -20 "$tmp/$1.log" >&2
    return 0
  fi
  got="$(readlink "$home/.config/zsh/os.capabilities" || true)"
  if [[ "$got" == */"$3" ]]; then ok "$1 -> $3"; else bad "$1: linked '${got:-nothing}', expected $3"; fi
}
links_for openrc "$tmp/no-such-marker" "$OPENRC"
links_for systemd "$tmp/marker" "$SYSTEMD"

((fails == 0)) || exit 2
