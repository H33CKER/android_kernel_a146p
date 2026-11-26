FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV CLANG_DIR=/opt/clang-r383902
ENV PATH=${CLANG_DIR}/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    bc \
    bison \
    build-essential \
    ca-certificates \
    ccache \
    cpio \
    curl \
    device-tree-compiler \
    flex \
    git \
    kmod \
    libelf-dev \
    liblz4-tool \
    libssl-dev \
    libxml2-utils \
    lzop \
    python3 \
    rsync \
    xz-utils \
    zip \
    zlib1g-dev \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

# Android 11 / clang-r383902: the exact compiler this Samsung source drop
# (Linux 4.19.191, MT6833) was configured and built with.
RUN mkdir -p ${CLANG_DIR} \
    && curl -fsSL "https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/heads/android11-release/clang-r383902.tar.gz" \
       | tar -xz -C ${CLANG_DIR} \
    && ${CLANG_DIR}/bin/clang --version

WORKDIR /kernel
