#!/bin/bash
set -euo pipefail

S6_OVERLAY_ARCH=x86_64
if [[ "${TARGETARCH:-}" == "amd64" ]]; then
    S6_OVERLAY_ARCH="x86_64"
elif [[ "${TARGETARCH:-}" == "arm64" ]]; then
    S6_OVERLAY_ARCH="aarch64"
elif [[ "${TARGETARCH:-}" == "arm/v6" || ( "${TARGETARCH:-}" == "arm" && "${TARGETVARIANT:-}" == "v6" ) ]]; then
    S6_OVERLAY_ARCH="armhf"
elif [[ "${TARGETARCH:-}" == "arm/v7" || "${TARGETARCH:-}" == "arm" ]]; then
    S6_OVERLAY_ARCH="arm"
elif [[ "${TARGETARCH:-}" == "386" ]]; then
    S6_OVERLAY_ARCH="i686"
elif [[ "${TARGETARCH:-}" == "riscv64" ]]; then
    S6_OVERLAY_ARCH="riscv64"
elif [[ "${TARGETARCH:-}" == "s390x" ]]; then
    S6_OVERLAY_ARCH="s390x"
fi

echo "Building with TARGETARCH=${TARGETARCH:-unset}, TARGETVARIANT=${TARGETVARIANT:-unset}, and S6_OVERLAY_ARCH=${S6_OVERLAY_ARCH}"

wget -qO- "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch.tar.xz" | tar -C / -Jxpf -
wget -qO- "https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-${S6_OVERLAY_ARCH}.tar.xz" | tar -C / -Jxpf -
