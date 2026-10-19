lowfi_VERSION=$1
BUILD_VERSION=$2

LOWFI_BINARY="lowfi-linux-x86_64"

wget "https://github.com/talwat/lowfi/releases/download/${lowfi_VERSION}/${LOWFI_BINARY}"
chmod +x "${LOWFI_BINARY}"

# One package for every suite: upstream ships one binary, so only the old
# ~<suite> version suffix ever differed. The fixed ~griffo keeps it below the
# distro's own build of the same version.
FULL_VERSION=$lowfi_VERSION-${BUILD_VERSION}~griffo_amd64
docker build . -t lowfi \
  --build-arg lowfi_VERSION=$lowfi_VERSION \
  --build-arg BUILD_VERSION=$BUILD_VERSION \
  --build-arg FULL_VERSION=$FULL_VERSION \
  --build-arg LOWFI_BINARY=$LOWFI_BINARY
id="$(docker create lowfi)"
docker cp $id:/lowfi_$FULL_VERSION.deb - > ./lowfi_$FULL_VERSION.deb
tar -xf ./lowfi_$FULL_VERSION.deb

rm -f "${LOWFI_BINARY}"
