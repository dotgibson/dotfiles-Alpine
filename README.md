<!-- Back to top link -->
<a id="readme-top"></a>

<!-- Project Shields -->
<div align="center"><nobr>

[![dotgibson][dotgibson-shield]][dotgibson-url]<!--
-->[![CI][ci-shield]][ci-url]<!--
-->![Last Commit][lastcommit-shield]<!--
-->[![Contributors][contributors-shield]][contributors-url]<!--
-->[![Forks][forks-shield]][forks-url]<!--
-->[![Stargazers][stars-shield]][stars-url]<!--
-->[![Issues][issues-shield]][issues-url]<!--
-->[![MIT License][license-shield]][license-url]

</nobr></div>

> [!NOTE]
> **Community-maintained.** This repo still gets every Core release, and its CI still
> runs, but new tools and features land first on the three fully maintained OS repos:
> [dotfiles-MacBook](https://github.com/dotgibson/dotfiles-MacBook),
> [dotfiles-Windows](https://github.com/dotgibson/dotfiles-Windows) and
> [dotfiles-Debian](https://github.com/dotgibson/dotfiles-Debian). Issues and pull
> requests are welcome; fixes here are best-effort.

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/dotgibson/">
    <img src="https://raw.githubusercontent.com/dotgibson/.github/main/profile/logo.png" alt="Logo" width="80" height="80">
  </a>

  <h3 align="center">🏔️ dotfiles-Alpine</h3>

  <p align="center">
    The Alpine OS-native layer — musl, apk, doas; the lean container / rescue box.
    <br />
    <a href="https://dotgibson.g3rt.com/docs"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://dotgibson.g3rt.com/playground/">View Demo</a>
    &middot;
    <a href="https://github.com/dotgibson/dotfiles-Alpine/issues/new?labels=bug">Report Bug</a>
    &middot;
    <a href="https://github.com/dotgibson/dotfiles-Alpine/issues/new?labels=enhancement">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#languages">Languages</a></li>
        <li><a href="#tools">Tools</a></li>
      </ul>
    </li>
    <li><a href="#getting-started">Getting Started</a></li>
    <li><a href="#whats-in-this-layer">What's In This Layer</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->
## About The Project

[![dotfiles-Alpine — terminal demo][product-screenshot]](https://dotgibson.g3rt.com)

**`dotfiles-Alpine` is the OS-native layer for Alpine Linux** — one node in a
cross-platform dotfiles system. The shared **Core** (zsh, tmux, Neovim, git,
starship, mise) is authored once in
[`dotfiles-core`](https://github.com/dotgibson/dotfiles-core) and vendored under
`core/` via `git subtree`, so a clone is self-contained. This repo adds only what
is genuinely Alpine: `apk`, `doas`, and the musl-aware build/install choices.

Alpine is stamped from the [`dotfiles-Fedora`](https://github.com/dotgibson/dotfiles-Fedora)
template per the [porting matrix][porting], but it is the **outlier** of the set
— musl instead of glibc — so more diverges here than on the other stamps. This is
the lean container / rescue-disk box; keep its layer small. The full docs live on
the [documentation site][docs].

The system is three layers, each building on the one below:

| Layer         | Lives in                                                                                              | Owns                                                  |
| ------------- | ----------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| **Core**      | [`dotfiles-core`](https://github.com/dotgibson/dotfiles-core) → vendored into every OS repo's `core/` | zsh, tmux, nvim, git, starship — identical everywhere |
| **OS-native** | `dotfiles-{MacBook,Windows,Fedora,Arch,Debian,openSUSE,Alpine,Gentoo}` (this repo among them)         | package manager, clipboard, paths                     |
| **Role**      | `dotfiles-Offense`, `dotfiles-Defense`                                                                | offensive / defensive tooling                         |

### Languages

No new languages — this layer is shell and package config over
[Core's language stack](https://github.com/dotgibson/dotfiles-core#languages).

### Tools

- [![Alpine Linux][alpine-shield]][alpine-url]
- [![apk][apk-shield]][apk-url]
- [![musl][musl-shield]][musl-url]
- [![BusyBox][busybox-shield]][busybox-url]
- [![doas][doas-shield]][doas-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->
## Getting Started

### Prerequisites

An Alpine box (or [Nura](#nura-postmarketos), which was postmarketOS), **Git**, and **`bash`**. A fresh Alpine ships only busybox `ash`,
but `bootstrap.sh` is a bash script — install it first with `apk add bash` (or
`doas apk add bash`), or the script won't exec. Also enable the **`community`**
repo in `/etc/apk/repositories` — most of the modern stack lives there. Everything
else is provisioned by `bootstrap.sh`.

### Installation

```sh
apk add bash git          # bash: bootstrap is a bash script (doas apk add … as non-root)
git clone https://github.com/dotgibson/dotfiles-Alpine ~/dotfiles-Alpine
cd ~/dotfiles-Alpine
./bootstrap.sh
exec zsh
```

`core/` is a vendored copy and is **already present** in a clone — there is no
submodule step. Run as **root**, or as a user with **doas** (or sudo) configured
— `bootstrap.sh` detects which to use, then provisions `apk` packages and
symlinks Core + the Alpine layer into place.

Flags: `--dry-run` (preview every link, change nothing), `--links-only` (re-link
without touching `apk`), `--only` / `--skip` (limit to some Core module groups),
`--desktop` (also install the i3 desktop, reached over RDP),
`--strict` (exit 1 if any best-effort install did not complete — they are listed
either way).
`DOTFILES_MISE_INSTALL=1 ./bootstrap.sh` also installs the **lean** mise runtime set
from Core's `mise/config.toml` — `node pnpm python ruby lua`, ~435 MiB. The rest (`rust`,
`go`, `java`, `zig`, `terraform`, ~1.8 GiB more) is deferred: it stays declared, is listed
as missing, and installs with `DOTFILES_MISE_INSTALL=all` or a later `mise install java`.
Lean by default because the full set filled an 8 GB VM (#221), and apk already ships
`go` and `cargo` on this layer. Runtimes are opt-in at all because on musl, ruby compiles
from source (node and python come as musl prebuilts). Installs run one at a time, rust
uses rustup's minimal profile plus rustfmt (~780 MiB, not 1.5 GiB), and bootstrap skips
the install below ~2 GiB of RAM+swap (that compile OOM-hangs a 1 GB VM) or too little
free disk: ~2 GiB for the lean set, ~4 GiB for `all`. Minimum disk, then: an 8 GB root
disk fits the lean set; `all` wants ~4 GiB free after the apk packages are in.
Without the flag, bootstrap lists what is missing; run `mise install` whenever you're ready.
Existing real files are moved aside as `<name>.pre-dotfiles.<epoch>` before
anything is linked over them — nothing is overwritten in place.

### Nura (postmarketOS)

Nura, called postmarketOS until release 26.12, is Alpine underneath, so the same commands
work there. Two things differ, and `bootstrap.sh` handles both: a new Nura starts with
`sudo` and no `doas` (bootstrap uses `sudo`, and installs `doas` beside it), and some of
its images boot systemd, where the daily job runs from a user timer instead of cron.
CI does a full install on Nura 26.12 in both editions, x86_64, in a container. It has not
been tried on a phone or tablet, and `--desktop` has not been tried on Nura at all.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- WHAT'S IN THIS LAYER -->
## What's In This Layer

Only what changes with the OS. The heavy lifting — the shell modules, editor, and
prompt — comes from vendored Core; this repo owns the Alpine specifics:

- `bootstrap.sh` — `apk` provision + Core/OS symlink wiring (idempotent)
- `install/packages.txt` — the `apk` package list (modern CLI stack)
- `os/alpine.zsh` — clipboard + package-manager aliases → `~/.config/zsh/80-os.zsh`
- `/etc/mise/config.toml` — written by bootstrap: disables mise's `foundry`
  (glibc-only prebuilt), sets `jobs = 1`, and pulls node (unofficial-builds.nodejs.org)
  and python (python-build-standalone) as musl prebuilts — system-wide, so the scheduled maint run gets it too
- `wsl/wsl.conf` — installed to `/etc/wsl.conf` on WSL (no systemd — OpenRC)
- `core/` — vendored from `dotfiles-core` (read-only here; edit upstream)

The things that actually bite on Alpine — musl (not glibc), `doas` (not sudo),
`ash` as the default shell, no MAC framework or flatpak, and WSL running OpenRC —
are written up on the hub, alongside the per-distro **[porting matrix][porting]**:

> **[→ dotfiles-Alpine on the documentation hub][repo-docs]**

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->
## Contributing

This is an **OS-native layer**, so the contribution rule is a boundary rule:

1. **Never hand-edit `core/`.** It is a vendored copy of `dotfiles-core` and is
   overwritten on the next sync. Fix shared config **upstream** in
   `dotfiles-core`, run `make audit` there, then `make sync` fans it out here.
2. **Keep changes genuinely Alpine.** If it would be identical on every distro,
   it belongs in Core; if it changes with the operator, it belongs in a role repo.
   Don't fight the musl grain — prefer `apk` / musl builds over prebuilt binaries.
3. **Green the lint gate.** This repo's CI runs shellcheck + `bash -n` / `zsh -n`
   on the repo-owned shell (the vendored `core/` is excluded — it is gated
   upstream). Run the same checks locally before you push:

   ```sh
   make check          # shellcheck · bash -n · zsh -n · markdownlint · gitleaks
   make hooks          # optional: run them automatically on every commit
   ```

   `make check` is a mirror of CI, not a second opinion: same tools, same flags,
   same excludes. A tool you don't have installed SKIPs rather than fails.

Bugs and ideas: open an
[issue](https://github.com/dotgibson/dotfiles-Alpine/issues).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- LICENSE -->
## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->
## Contact

Garrett Allen - [@gerrrrt](https://x.com/gerrrrt) - [LinkedIn](https://linkedin.com/in/garrettallen2)

Project Link: [dotgibson](https://github.com/dotgibson/)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- Markdown Links & Images -->
[product-screenshot]: assets/demo.gif
[repo-docs]: https://dotgibson.g3rt.com/docs/repos/dotfiles-Alpine
[porting]: https://dotgibson.g3rt.com/docs/reference/porting-matrix
[dotgibson-shield]: https://img.shields.io/github/v/release/dotgibson/dotfiles-core?style=plastic&label=dotgibson&labelColor=181717&logo=data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAIAAAD8GO2jAAAF1klEQVR4nLSWbUxT7RnHr9PT09MXSltaoC9QXkqR16Iwhb0Iw8VYYE7jPri5aBaZzpmFZbpolpn4QeMyM%2BM%2B7MVt0Q9LNJIlxCzqxGWS6aKAig51vBQKIi3QltpCS0%2Fbc879pD1N3%2Bnz4fG5Pl2977v%2F331d131f5%2BZrddWQZAgAgy9uCRlefICzT6GeIsP%2FXF15kahmu9JglGmLRQoRQdIQWgu77BuWGe%2Fo%2BOqym8odApaWomTT1%2Bl2HqirahaTuJ9kQMggkgYhDRGfRiQDZBi9fuf52%2BD7l1b3ZhRcmq%2FMnBHmibuO7fvWoTalVoDjQRwL8RGgEOtzB0MbtBDnkRjGR0AgTK%2BQfNukr1LKXlhXKZpJSxTKGoFSq9vf16tQ8%2FiEh094Vu0L449mLGMup20DRWuFYVCiFm%2BvU36nTbOlMB%2BnCDxIOBzhvv6nFpc3TS0dUKDRHzh1Jk9O8wlPYN326Oa%2FJobnN8shAOxqKjrdXa8WSnGKWPewR%2FuHLG5P8oKUFJHi%2FH19F6UKEQ%2BnbJap27%2B%2BtWR15VAHgLkV%2F%2F0xW6OuQCfNE4PgmyX6f0xZKYbJDuj43lmtoYqHU%2FaZdwNXr4eoUG51zqgw%2B%2FCtrbm0UCeRynBhqVj2YC4RNC%2FuqStbKkydAODzeO7%2B6QYTpnOIYgB729R729RY9DAGafb0wDOHLwAA5vKK1mJNFoCpsxeLLn%2Fy91uU359719%2FfVXL%2BSM35IzU9rcXciCcQujz0imOfbGhOB0jkGo2hFQBW7Quzr0Zzq6vyBT%2FuKY%2BHErfBmQWLK1Lhr6l1OkleCqC0poPb%2FuTwv3OrA8DPDhgkokgLmLX77o86kqcGJmaj5xjr1JWlAAr1Js75MDEGAAI%2B1mvWX%2F1JY29XmYDPS5ZoNsrM24si1xSh3%2FRbGBYlz%2F73g41ztqliqYv1onyVHgDocMjjXASAKycavlqnZBHa2ajcasjv%2B8MbAPhRV9nI5MezB41crIPPHWOW9Gtl9XhDDCMCokIqSwGQ4shvyucFhEQCnqlSdm9k%2BdKt6XM%2FqO7aof7t8YbIIW5SHdpVIhUTAOAP0L8bmM3MHgJwByidQCgnhSmAqOEYnQ8AgRBr%2FuUzKsgggIs3pyVCfkeTCgAmFtaNOgm39C%2F3511r2W8JYvIAJbIaAwQ3vKAEoVgRaTQIBYKxqxgMs6euvdUXiQDgeHd5rV7K1fb2kC2rOgaYghQBMJ5grI3HUGuuhQiNIOWq8sy%2FLTgCKplgT0ZtCyprWw7%2FvKCyNr6yQqYg8cim59a9KQDnwv84R1%2F99UwAzsMya4vxeOYLN7YePGG%2BcAPjxXS%2BoavknFfOlRTAh8nHKNqLa1v2ZwK6dxQZtHk5ahu3%2FcYmLsoh%2B%2FsUgN%2BztDQzEvkYFBurGnan%2FS1%2B1P98L1FbxLIPzh193X%2FtwbmjiGUBYHd5nVFRCABPlxdtfh%2B3LHGKxof%2Bqo90C6yj58yi9Tm1kWjr94ZXsGhTuDuynAx2z0245yY4X06Kf9HWFd0N%2BuPbsUR64%2B3a57Erig2qIoOIlJSUNE69GWTZRFufXvRNL%2Fo2ywyJE1fMP6xWqHBEP5yfvP7%2FbAAAsFufG01mkVCqkGvLyrbNTD2mw9kfDckmE0oudx9rUZfhiF5Zd%2F%2F00QDF0NkBTJhanB3e0riHJIRKhXarqWfdu%2Bx0WnOot1ftuNR90lhQzEO0L7B2YvCm3b%2BWNI%2ByffSLq757%2BPcquYaIvBtgdcXycuzO9MzTFdccd9IwDNMVlDaXbzPXtxsVhQRDEQzl8i6d%2Buf12Y%2BONDVMo6vOfHWJxHLz3l811u8WAEZABCNAAHSI8n8k2HABKRJjLJ8JECxFMAE%2BHXhiGb7yn35vcCNDKVsEcSuv%2BEpn%2B7Etla0CwAQIOBLBhrkt85kAnwm8mX95e%2FTOa9vUZiIxQI43r0Kura9uN5SYNMoyuVDGZ2nK73C65iy28Rezo44152bSKYAvz3ifVA1lDn0WAAD%2F%2F%2FWvXexgMwqgAAAAAElFTkSuQmCC
[dotgibson-url]: https://github.com/dotgibson/dotfiles-core/releases/latest
[ci-shield]: https://img.shields.io/github/check-runs/dotgibson/dotfiles-Alpine/main?style=plastic&logo=githubactions&logoColor=white&label=CI
[ci-url]: https://github.com/dotgibson/dotfiles-Alpine/actions/workflows/lint.yml
[lastcommit-shield]: https://img.shields.io/github/last-commit/dotgibson/dotfiles-Alpine?branch=main&style=plastic&logo=git&logoColor=white
[contributors-shield]: https://img.shields.io/github/contributors/dotgibson/dotfiles-Alpine.svg?style=plastic&logo=github
[contributors-url]: https://github.com/dotgibson/dotfiles-Alpine/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/dotgibson/dotfiles-Alpine.svg?style=plastic&logo=github
[forks-url]: https://github.com/dotgibson/dotfiles-Alpine/network/members
[stars-shield]: https://img.shields.io/github/stars/dotgibson/dotfiles-Alpine.svg?style=plastic&logo=github
[stars-url]: https://github.com/dotgibson/dotfiles-Alpine/stargazers
[issues-shield]: https://img.shields.io/github/issues/dotgibson/dotfiles-Alpine?style=plastic&logo=github
[issues-url]: https://github.com/dotgibson/dotfiles-Alpine/issues
[license-shield]: https://img.shields.io/github/license/dotgibson/dotfiles-Alpine.svg?style=plastic
[license-url]: https://github.com/dotgibson/dotfiles-Alpine/blob/main/LICENSE
[docs]: https://dotgibson.g3rt.com/docs
[alpine-shield]: https://img.shields.io/badge/Alpine_Linux-0D597F?style=plastic&logo=alpinelinux&logoColor=white
[alpine-url]: https://alpinelinux.org
[apk-shield]: https://img.shields.io/badge/apk-0D597F?style=plastic
[apk-url]: https://wiki.alpinelinux.org/wiki/Alpine_Package_Keeper
[musl-shield]: https://img.shields.io/badge/musl_libc-425265?style=plastic
[musl-url]: https://musl.libc.org
[busybox-shield]: https://img.shields.io/badge/BusyBox-425265?style=plastic
[busybox-url]: https://busybox.net
[doas-shield]: https://img.shields.io/github/v/tag/Duncaen/OpenDoas?sort=semver&style=plastic&logo=gnometerminal&logoColor=24283B&label=doas&labelColor=BB9AF7&color=3D59A1
[doas-url]: https://github.com/Duncaen/OpenDoas
