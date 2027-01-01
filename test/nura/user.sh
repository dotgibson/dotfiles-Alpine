#!/usr/bin/env bash
# test/nura/user.sh <openrc|systemd> — install for real as an ordinary user, and check it.
# Runs inside the system test/nura/rootfs.sh built. Never run it on a machine you keep.
set -uo pipefail
[[ -e /throwaway ]] || { echo "only inside the test system" >&2; exit 1; }
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." || exit 1
init="$1"
rc=0
ok() { printf '  ok   %s\n' "$*"; }
bad() {
  printf '  FAIL %s\n' "$*" >&2
  rc=1
}
section() { printf '\n== %s\n' "$*"; }
export DOTFILES_NO_AUTOTMUX=1 TERM=xterm-256color

section "before"
grep -E '^(ID|ID_LIKE|VERSION_ID)=' /etc/os-release
if command -v doas; then echo "starts with doas"; else echo "starts with sudo only"; fi

section "bootstrap"
./bootstrap.sh --strict || bad "bootstrap exited $?"
section "bootstrap again changes nothing"
if ./bootstrap.sh --strict >/tmp/second.log 2>&1; then ok "second run"; else bad "second run: $(tail -n 30 /tmp/second.log)"; fi
# On systemd os.capabilities is relinked on every run: Core links the OpenRC one first.
if grep -E 'cargo build|go install|linked:|relinking' /tmp/second.log | grep -v 'os\.capabilities'; then bad "the second run did something again"; fi
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/go/bin:$PATH"

section "tools"
for t in zsh tmux eza bat fd rg zoxide fzf delta btop atuin starship yazi viddy lazygit nvim \
  tree-sitter mise sesh duf glow git gcc cargo doas sudo; do
  command -v "$t" >/dev/null || bad "missing: $t"
done
if nvim --headless +'if !has("nvim-0.12") | cquit | endif' +qa >/tmp/nvim.log 2>&1; then
  ok "Neovim is 0.12 or newer"
else
  bad "Neovim: $(tail -n 5 /tmp/nvim.log)"
fi

section "the shell"
if [[ "$(awk -F: '$1 == "tester" { print $7 }' /etc/passwd)" == */zsh ]]; then ok "zsh is the login shell"; else bad "zsh is not the login shell"; fi
complaint="$(zsh -lic true </dev/null 2>&1 >/dev/null)"
if [[ -z "$complaint" ]]; then ok "zsh starts without a complaint"; else bad "zsh says: $complaint"; fi
zsh -lic core-doctor </dev/null 2>&1 | tail -n 60
if out="$(zsh -ic 'up -n' </dev/null 2>&1)"; then ok "up -n: $(tail -n 1 <<<"$out")"; else bad "up -n: $(tail -n 20 <<<"$out")"; fi

section "the daily job"
declared="$(readlink ~/.config/zsh/os.capabilities)"
want=os/alpine.capabilities
[[ "$init" == systemd ]] && want=os/alpine.systemd.capabilities
if [[ "$declared" == */"$want" ]]; then ok "declares $want"; else bad "declares $declared, expected $want"; fi
zsh -ic maint-install </dev/null || bad "maint-install"
if [[ "$init" == systemd ]]; then
  systemctl --user list-timers --all --no-pager | tee /tmp/timers
  if grep -q dotfiles /tmp/timers; then ok "a user timer holds it"; else bad "no timer"; fi
else
  if crontab -l | grep -F dotfiles-maint; then ok "the crontab holds it"; else bad "nothing in the crontab"; fi
fi
exit "$rc"
