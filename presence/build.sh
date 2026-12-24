#!/usr/bin/env bash
# Builds the add-on image for every architecture in config.json.
#
#   ./build.sh          build only
#   ./build.sh --push   build and push to Docker Hub (run "docker login" first)
#
# Set GO_DAEMON_PATH to build a local copy of go-daemon instead of the released one.
set -euo pipefail
cd "$(dirname "$0")"

output=(--output type=cacheonly)
[[ "${1:-}" == "--push" ]] && output=(--push)

source=()
if [[ -n "${GO_DAEMON_PATH:-}" ]]; then
    if [[ "${1:-}" == "--push" ]]; then
        echo "Refusing to push an image built from a local copy" >&2
        exit 1
    fi
    source=(--build-context "source=${GO_DAEMON_PATH}")
fi

version=$(jq -r .version config.json)
image=$(jq -r .image config.json)

declare -A platforms=(
    [aarch64]=linux/arm64
    [amd64]=linux/amd64
    [armhf]=linux/arm/v6
    [armv7]=linux/arm/v7
)

for arch in $(jq -r '.arch[]' config.json); do
    echo "== ${arch} ${version}"
    docker buildx build "${output[@]}" "${source[@]}" \
        --provenance=false \
        --platform "${platforms[$arch]}" \
        --build-arg BUILD_ARCH="${arch}" \
        --build-arg BUILD_VERSION="${version}" \
        --build-arg BUILD_REF="$(git rev-parse HEAD)" \
        --build-arg BUILD_DATE="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
        --tag "${image/\{arch\}/$arch}:${version}" \
        .
done
