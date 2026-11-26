# Docker build

Builds the SM-A146P (`a14xm`, MediaTek MT6833) kernel in a container using the
same Android 11 `clang-r383902` toolchain the defconfig was generated with.

## Requirements

- Docker (Linux containers)
- About 4 GB of free Docker disk space per build volume, plus ~2 GB for the image
- 4 GB of RAM for the Docker VM is enough for `-j4`

## Usage

```sh
# from the repository root
docker/build.sh

# optional overrides
JOBS=8 docker/build.sh
DEFCONFIG=a14xm_00_defconfig docker/build.sh
```

The script:

1. builds the `a146p-kernel-build` image (Ubuntu 20.04 + build deps + clang),
2. copies the source tree into the `a146p-src` Docker volume on first run,
3. runs `a14xm_defconfig` and a full `make` with `LLVM=1 LLVM_IAS=1`.

Outputs land in the volume under `/kernel/out`:

```
out/arch/arm64/boot/Image
out/arch/arm64/boot/Image.gz
out/arch/arm64/boot/dts/mediatek/*.dtb
out/**/*.ko
out/build.log
```

To copy the kernel image out:

```sh
docker run --rm -v a146p-src:/kernel -v "$PWD/out:/host" \
    a146p-kernel-build cp /kernel/out/arch/arm64/boot/Image.gz /host/
```

## Status

Verified: full build succeeds with `a14xm_defconfig` using clang-r383902
(Android 11, clang 11.0.1) and `LLVM=1 LLVM_IAS=1`.
