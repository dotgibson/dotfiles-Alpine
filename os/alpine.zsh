# dotfiles-Alpine/os/alpine.zsh
# ──────────────────────────────────────────────────────────────────────────────
# The Alpine OS-native shell layer. Symlinked to ~/.config/zsh/80-os.zsh and loaded
# AFTER Core (tools/aliases/functions). Alpine-specific only.
#
# Alpine realities reflected here: doas (not sudo), apk (not dnf), musl, and a
# busybox userland where many "classic" commands are applets with fewer flags.
# No SELinux/AppArmor block and no flatpak helpers — Alpine ships neither.
#
# Clipboard logic lives in Core's cross-OS `clip`/`clip-paste`; this layer just
# points pbcopy/pbpaste at them (and on a headless Alpine there may be no
# backend at all, which is expected).
# ──────────────────────────────────────────────────────────────────────────────
[[ $- == *i* ]] || return 0

[[ -d "$HOME/.local/bin" && ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin${PATH:+:$PATH}"
[[ -d "$HOME/.cargo/bin" && ":$PATH:" != *":$HOME/.cargo/bin:"* ]] && export PATH="$HOME/.cargo/bin${PATH:+:$PATH}"

# ── privilege tool: doas is Alpine's default. Alias sudo->doas so muscle memory
# (and most interactive commands) work even where sudo isn't installed.
if ! command -v sudo >/dev/null 2>&1 && command -v doas >/dev/null 2>&1; then
  alias sudo='doas'
fi
# Resolve the right prefix for the apk aliases below (empty when root).
if [[ "$(id -u)" -eq 0 ]]; then _ASU=""
elif command -v doas >/dev/null 2>&1; then _ASU="doas "
else _ASU="sudo "; fi

# ── Clipboard: delegate to Core's cross-OS scripts ────────────────────────────
command -v clip       >/dev/null && alias pbcopy='clip'
command -v clip-paste >/dev/null && alias pbpaste='clip-paste'

# ── tool completions / shell hooks: Core's, not this layer's ──────────────────
# The direnv hook and gh completion are initialised by core/zsh/00-tools.zsh (band 00,
# dotfiles-core#449) — the lint gate fails an OS layer that grows its own copy back.

# ── conveniences ──────────────────────────────────────────────────────────────
# This checkout, wherever it was cloned: the layer is sourced through a symlink into the repo.
_alpine_repo="${${(%):-%N}:A:h:h}"
if [[ -d "$_alpine_repo/os" && -f "$_alpine_repo/bootstrap.sh" ]]; then
  alias dotsync="cd ${(q)_alpine_repo}"
else
  alias dotsync='cd "$HOME/dotfiles-Alpine"'   # fallback: the documented clone path
fi
unset _alpine_repo
command -v op >/dev/null 2>&1 && alias opsignin='eval "$(op signin)"'
alias localip='ip -brief -4 addr show scope global'

# ── WSL-only niceties ─────────────────────────────────────────────────────────
# WSL detection is Core's (_core_is_wsl in core/zsh/00-tools.zsh, dotfiles-core#449) — the
# lint gate fails an OS layer that grows its own back. The function guard keeps this quiet
# if the layer is ever sourced without Core's 00-tools.zsh; it is NOT a local fallback.
if (( $+functions[_core_is_wsl] )) && _core_is_wsl; then
  alias open='explorer.exe'
  command -v wslview >/dev/null && alias xdg-open='wslview'
  [[ -n "${WINHOME:-}" ]] && alias cdwin='cd "$WINHOME"'
fi

# ── Alpine ships fd as `fd` (not fdfind) — 00-tools.zsh already resolved this. ───

# ── apk quality-of-life (privilege prefix baked in at definition time) ────────
alias apku="${_ASU}apk update && ${_ASU}apk upgrade"
alias apki="${_ASU}apk add"
alias apkr="${_ASU}apk del"
alias apks='apk search'
alias apkw='apk info --who-owns'   # which package owns a file
alias apkl='apk info -L'           # list files a package installed
alias apkv='apk version'           # show upgradable packages
# apk has no transaction "undo"; keep installs deliberate. `apk cache` manages
# the local package cache if you enable it.

# ── atuin daemon: the no-systemd path (dotfiles-core#335) ─────────────────────
# Core ships atuin/config.toml with [daemon] OFF; the per-machine flip is atuin's own env
# override, set HERE — never by editing that vendored file, which is identical across eight
# repos and overwritten on the next sync.
#
# Alpine is the case the design was shaped around: OpenRC has no per-user service
# supervision, so there is no unit to install and nothing to enable. AUTOSTART hands the
# lifecycle to the atuin client itself, which starts and health-checks the daemon on demand.
# Core's guard (00-tools.zsh) deliberately STANDS DOWN when it sees AUTOSTART — with the
# client supervising, an absent socket is its cue to start one, not a fault to disable on.
# (AUTOSTART is mutually exclusive with systemd_socket; we use neither a socket unit nor a
# service, so that never applies here.)
#
# NOT in a container. This repo targets containers as much as hosts, and a per-container
# history daemon buys nothing: the container usually outlives one shell by seconds, and the
# daemon would be started and killed with it. Both markers are checked because Docker writes
# /.dockerenv while Podman and most OCI runtimes write /run/.containerenv.
# Override with CORE_ATUIN_DAEMON=1 in ~/.config/zsh/99-local.zsh for a long-lived container
# where the daemon does pay (a dev container you keep for days).
if [[ -n ${HAVE_ATUIN:-} ]]; then
  if [[ -f /.dockerenv || -f /run/.containerenv ]] && [[ ${CORE_ATUIN_DAEMON:-} != 1 ]]; then
    : # containerised → leave the daemon off; atuin writes SQLite directly, as Core ships it
  else
    export ATUIN_DAEMON__ENABLED=true
    export ATUIN_DAEMON__AUTOSTART=true
  fi
fi

unset _ASU

# ── auto-start/attach tmux for interactive terminals ─────────────────────────
# DEFERRED TO THE FIRST PROMPT, deliberately — do not "simplify" this back to an
# inline `tmux attach`. This fragment is the OS band (80-), and the loader still has
# the role band (85-<role>.zsh) and the host-local band (99-local.zsh) to source
# after it. Attaching inline blocked the loader mid-run: on an interactive TTY those
# later fragments did not load until you EXITED tmux, so a role alias or a
# 99-local.zsh override was silently missing inside every tmux session — the one
# place you actually work. A one-shot precmd hook fires after the whole rc is
# sourced, so the full load order completes first.
#
# DOTFILES_NO_AUTOTMUX skips the whole thing — the fleet's one opt-out name (MacBook,
# openSUSE and Gentoo read it too). Any harness that drives an interactive zsh and must not
# land in tmux exports it: dotfiles-core's README hero render sources this layer from inside
# vhs, and without the knob the hook fired at the first prompt and typed the whole tour into
# a fresh `main` session (dotgibson/dotfiles-core#877). Core's gen-hero-tape.sh refuses to
# render on a layer that does not honour it.
if command -v tmux >/dev/null 2>&1 \
   && [[ -z "$TMUX" && -z "${DOTFILES_NO_AUTOTMUX:-}" && -t 1 && "${TERM_PROGRAM:-}" != "vscode" ]]; then
  autoload -Uz add-zsh-hook
  _alpine_tmux_autostart() {
    # Unhook BEFORE attaching: tmux is not exec'd, so control returns here when you
    # detach — without this the hook would re-attach at the next prompt and you
    # could never get back to a bare shell.
    add-zsh-hook -d precmd _alpine_tmux_autostart
    unfunction _alpine_tmux_autostart
    # The desktop terminal (core/linux-desktop/i3/term) names its own session, so it does not
    # mirror an ssh login. Core sets detach-on-destroy off globally; turn it back on for this
    # session, or closing it drops you into another one instead of ending the login.
    _alpine_tmux_s="${DOTFILES_TMUX_SESSION:-main}"
    tmux attach -t "$_alpine_tmux_s" \; set-option -t "$_alpine_tmux_s" detach-on-destroy on 2>/dev/null \
      || tmux new-session -s "$_alpine_tmux_s" \; set-option -t "$_alpine_tmux_s" detach-on-destroy on
    unset _alpine_tmux_s
  }
  add-zsh-hook precmd _alpine_tmux_autostart
fi
