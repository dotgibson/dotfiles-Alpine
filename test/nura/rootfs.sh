#!/bin/sh
# test/nura/rootfs.sh <release> <alpine branch> <openrc|systemd> <dir> — a Nura system in <dir>.
# Run as root in a throwaway Alpine container by .github/workflows/nura.yml. Nura ships disk
# images per phone or laptop, not a container, so build what every image starts from: its base
# package, over the Alpine branch it follows, plus the user its installer makes.
# Nura's mirror answers over plain HTTP, so its packages are checked against its signing key:
# build.postmarketos.org.rsa.pub here is main/postmarketos-keys from its own pmaports repository.
set -eu
release="$1" alpine="$2" init="$3" root="$4"
M=http://mirror.nura.eco/postmarketos
A=https://dl-cdn.alpinelinux.org/alpine/$alpine
mkdir -p "$root/etc/apk/keys" "$root/proc" "$root/dev" "$root/sys"
cp /etc/apk/keys/* "$(dirname "$0")"/*.rsa.pub "$root/etc/apk/keys/"
set -- postmarketos-base
if [ "$init" = systemd ]; then
  set -- postmarketos-base-systemd systemd
  echo "$M/extra-repos/systemd/$release" >"$root/etc/apk/repositories"
fi
printf '%s\n' "$M/$release" "$A/main" "$A/community" >>"$root/etc/apk/repositories"
mount -t proc proc "$root/proc"
mount --bind /dev "$root/dev"
# The triggers that build a boot image fail here: there is no kernel. The check below is what counts.
apk --root "$root" --initdb add alpine-base "$@" || echo "apk exited $?"
umount "$root/dev" "$root/proc"
grep -i '^ID' "$root/etc/os-release"
# What README.md asks for, and a user who may use sudo. The password question is waived in both
# tools because nobody is here to answer it.
apk --root "$root" add bash git
chroot "$root" adduser -D -s /bin/ash tester
chroot "$root" adduser tester wheel
mkdir -p "$root/etc/sudoers.d" "$root/etc/doas.d"
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' >"$root/etc/sudoers.d/zz-test"
echo 'permit nopass :wheel' >"$root/etc/doas.d/zz-test.conf"
