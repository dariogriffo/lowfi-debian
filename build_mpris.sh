#!/bin/bash
# Builds lowfi-mpris: lowfi compiled from the upstream tag with the "mpris"
# feature. Upstream's release binary (what build_debian.sh repackages as
# lowfi) is built without it. amd64 only, like the lowfi package.
set -euo pipefail

lowfi_VERSION=${1:-}
BUILD_VERSION=${2:-}

if [ -z "$lowfi_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <lowfi_version> <build_version>"
    echo "Example: $0 2.0.7 4"
    exit 1
fi

FULL_VERSION=${lowfi_VERSION}-${BUILD_VERSION}~griffo_amd64
LOWFI_SRC=lowfi-src

rm -rf "$LOWFI_SRC"
mkdir -p "$LOWFI_SRC"
if ! wget -q "https://github.com/talwat/lowfi/archive/refs/tags/${lowfi_VERSION}.tar.gz" -O "$LOWFI_SRC.tar.gz"; then
    echo "❌ Failed to download the lowfi ${lowfi_VERSION} source"
    exit 1
fi
tar -xzf "$LOWFI_SRC.tar.gz" -C "$LOWFI_SRC" --strip-components=1
rm -f "$LOWFI_SRC.tar.gz"
for f in Cargo.toml Cargo.lock LICENSE data/chillhop.txt; do
    if [ ! -f "$LOWFI_SRC/$f" ]; then
        echo "❌ Unexpected source layout: $LOWFI_SRC/$f not found"
        exit 1
    fi
done
if ! grep -q '^mpris = ' "$LOWFI_SRC/Cargo.toml"; then
    echo "❌ lowfi ${lowfi_VERSION} has no \"mpris\" feature in Cargo.toml"
    exit 1
fi

docker build . -f Dockerfile.mpris -t lowfi-mpris \
  --build-arg lowfi_VERSION="$lowfi_VERSION" \
  --build-arg BUILD_VERSION="$BUILD_VERSION" \
  --build-arg FULL_VERSION="$FULL_VERSION" \
  --build-arg LOWFI_SRC="$LOWFI_SRC"
id="$(docker create lowfi-mpris)"
docker cp "$id:/lowfi-mpris_$FULL_VERSION.deb" - | tar -x
docker rm "$id" > /dev/null

rm -rf "$LOWFI_SRC"
echo "✅ lowfi-mpris_$FULL_VERSION.deb"
