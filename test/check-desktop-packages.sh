#!/usr/bin/env bash
# test/check-desktop-packages.sh — the package gate, on install/desktop-packages.txt.
# The same checks as the main list, on the names `./bootstrap.sh --desktop` installs.
exec bash "$(dirname -- "${BASH_SOURCE[0]}")/check-packages.sh" install/desktop-packages.txt
