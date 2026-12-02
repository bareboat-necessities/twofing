#!/bin/bash
set -euo pipefail

suite=${1:?Debian suite required}
arch=${2:?Debian architecture required}
export SOURCE_DATE_EPOCH=${3:?source commit timestamp required}
archive=${4:?source archive required}
output=${5:?artifact directory required}
export DEBIAN_FRONTEND=noninteractive
export DEB_BUILD_OPTIONS="${DEB_BUILD_OPTIONS:+$DEB_BUILD_OPTIONS }noautodbgsym"

case "$suite" in
    bookworm) revision=deb12u1 ;;
    trixie) revision=deb13u1 ;;
    *) echo "Unsupported Debian suite: $suite" >&2; exit 1 ;;
esac
case "$arch" in
    amd64|arm64|armhf) ;;
    *) echo "Unsupported Debian architecture: $arch" >&2; exit 1 ;;
esac
. /etc/os-release
test "$ID" = debian
test "$VERSION_CODENAME" = "$suite"
test "$(dpkg --print-architecture)" = "$arch"
[[ "$SOURCE_DATE_EPOCH" =~ ^[0-9]+$ ]]

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/twofing"
tar -xf "$archive" -C "$work/twofing"
mkdir -p "$output"
output=$(realpath "$output")
cd "$work/twofing"

apt-get update
apt-get install -y --no-install-recommends build-essential dpkg-dev
apt-get build-dep -y --no-install-recommends .

base_version=$(dpkg-parsechangelog -S Version)
maintainer=$(dpkg-parsechangelog -S Maintainer)
stamp=$(date -u -d "@$SOURCE_DATE_EPOCH" +%Y%m%d%H%M)
build_date=$(LC_ALL=C date -u -R -d "@$SOURCE_DATE_EPOCH")
version="$base_version+$revision+$stamp"
dpkg --validate-version "$version"
dpkg --compare-versions "$version" gt 0.7.3-1.trixie1

{
    printf 'twofing (%s) %s; urgency=medium\n\n' "$version" "$suite"
    printf '  * Build Debian packages from this source commit.\n\n'
    printf ' -- %s  %s\n\n' "$maintainer" "$build_date"
    cat debian/changelog
} > debian/changelog.release
mv debian/changelog.release debian/changelog

# Build one canonical Architecture: all source companion in each suite.
if [[ "$arch" = amd64 ]]; then
    (cd "$work" && dpkg-source -b twofing)
    source_files=("$work/twofing_$version.dsc" "$work/twofing_$version.tar.xz")
    package="$work/source-package"
    install -d "$package/DEBIAN" "$package/usr/src/twofing" "$package/usr/share/doc/twofing-src"
    install -m 0644 "${source_files[@]}" "$package/usr/src/twofing/"
    install -m 0644 debian/copyright "$package/usr/share/doc/twofing-src/"
    gzip -n -9 < debian/changelog > "$package/usr/share/doc/twofing-src/changelog.gz"
    cat > "$package/DEBIAN/control" <<EOF
Package: twofing-src
Source: twofing
Version: $version
Architecture: all
Section: devel
Priority: optional
Maintainer: $maintainer
Homepage: https://github.com/bareboat-necessities/twofing
Description: Debian source files for twofing
 This package installs the source description and archive under
 /usr/src/twofing/ for extraction with dpkg-source.
EOF
    dpkg-deb --root-owner-group --build "$package" "$output/twofing-src_${version}_all.deb"
    install -m 0644 "${source_files[@]}" "$output/"
fi

dpkg-buildpackage --build=binary --no-sign
stem="$work/twofing_${version}_$arch"
install -m 0644 "$stem.deb" "$stem.buildinfo" "$stem.changes" "$output/"
