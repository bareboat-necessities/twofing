#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

suite=${1:?Debian suite required}
arch=${2:?Debian architecture required}
directory=$(realpath "${3:?artifact directory required}")
. /etc/os-release
test "$ID" = debian
test "$VERSION_CODENAME" = "$suite"
test "$(dpkg --print-architecture)" = "$arch"

shopt -s nullglob
packages=("$directory"/twofing_*_"$arch".deb)
test "${#packages[@]}" -eq 1
runtime=${packages[0]}
test "$(dpkg-deb -f "$runtime" Package)" = twofing
test "$(dpkg-deb -f "$runtime" Architecture)" = "$arch"
version=$(dpkg-deb -f "$runtime" Version)

apt-get update
apt-get install -y --no-install-recommends "$runtime"
test "$(dpkg-query -W -f='${Version}' twofing)" = "$version"
twofing --version | grep -Fx 'twofing, the two-fingered daemon'
test -s /etc/udev/rules.d/70-touchscreen-raspberrypi.rules
test -s /usr/share/doc/twofing/examples/70-twofing.conf
test -s /usr/share/doc/twofing/examples/twofing.xsession
test -s /usr/share/doc/twofing/examples/twofing.xreset
test ! -e /usr/share/X11/xorg.conf.d/70-twofing.conf
test ! -e /etc/X11/Xsession.d/90twofing
test ! -e /etc/X11/Xreset.d/90twofing

if [[ "$arch" = amd64 ]]; then
    source_package="$directory/twofing-src_${version}_all.deb"
    apt-get install -y --no-install-recommends dpkg-dev "$source_package"
    test "$(dpkg-query -W -f='${Architecture} ${Version}' twofing-src)" = "all $version"
    source_dir=/usr/src/twofing
    cmp "$source_dir/twofing_$version.dsc" "$directory/twofing_$version.dsc"
    cmp "$source_dir/twofing_$version.tar.xz" "$directory/twofing_$version.tar.xz"
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    dpkg-source --require-strong-checksums -x "$source_dir/twofing_$version.dsc" "$work/twofing"
    test -s "$work/twofing/twofingemu.c"
    test "$(dpkg-parsechangelog -l "$work/twofing/debian/changelog" -S Version)" = "$version"
fi
