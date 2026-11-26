#!/usr/bin/env bash
# Reproducible Docker build for the SM-A146P (a14xm / MT6833) kernel.
#
# Usage:
#   docker/build.sh              # build in a Docker volume
#   JOBS=8 docker/build.sh       # override parallelism
#
# The first run copies the source tree into the "a146p-src" volume and
# performs a full build. Later runs reuse the volume and its object files.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${IMAGE:-a146p-kernel-build}"
VOLUME="${VOLUME:-a146p-src}"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"
DEFCONFIG="${DEFCONFIG:-a14xm_defconfig}"

docker volume inspect "${VOLUME}" >/dev/null 2>&1 || docker volume create "${VOLUME}" >/dev/null

docker build -t "${IMAGE}" "${ROOT}/docker"

# Populate the volume on first use (skip the VCS metadata and build output).
if ! docker run --rm -v "${VOLUME}:/kernel" "${IMAGE}" test -f /kernel/Makefile; then
    docker run --rm \
        -v "${VOLUME}:/kernel" \
        -v "${ROOT}:/host:ro" \
        "${IMAGE}" \
        bash -c 'cd /kernel && tar -C /host \
            --exclude=./.git --exclude=./out --exclude=./toolchain \
            --exclude=./docker -cf - . | tar -xf -'
fi

docker run --rm -v "${VOLUME}:/kernel" "${IMAGE}" bash -c "
    set -o pipefail
    export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=clang LLVM=1 LLVM_IAS=1
    make O=/kernel/out KCFLAGS=-w CONFIG_SECTION_MISMATCH_WARN_ONLY=y ${DEFCONFIG}
    make O=/kernel/out KCFLAGS=-w CONFIG_SECTION_MISMATCH_WARN_ONLY=y -j${JOBS} \
        2>&1 | tee /kernel/out/build.log
"

echo "Kernel image: out/arch/arm64/boot/Image (inside volume ${VOLUME})"
