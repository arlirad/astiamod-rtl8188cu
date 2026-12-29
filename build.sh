#!/bin/sh
# Build rtl8188cu.km against an Astia kernel source tree and astiamod-wifi.
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
kernel=${ASTIA_KERNEL_SOURCE_DIR:-$root/../astiakrn}
wifi_include=${ASTIA_WIFI_INCLUDE_DIR:-$root/../astiamod-wifi/src/include}
cxx=${CXX:-clang++}
ld=${LD:-ld.lld}
out=${RTL8188CU_BUILD:-$root/build}
arch=${ASTIA_ARCH:-x86_64}

if [ ! -f "$kernel/include/astia/module.hpp" ] ||
   [ ! -f "$kernel/include/astia/api/wifi.h" ]; then
    echo "Astia kernel source missing public module/wifi headers: $kernel" >&2
    exit 1
fi

if [ ! -f "$wifi_include/wifi.hpp" ]; then
    echo "astiamod-wifi header missing: $wifi_include/wifi.hpp" >&2
    exit 1
fi

if ! command -v "$ld" >/dev/null 2>&1; then
    echo "linker not found: $ld" >&2
    exit 1
fi

mkdir -p "$out"
build=$out/cmake

cmake -S "$root" -B "$build" -G Ninja \
    -DASTIA_KERNEL_SOURCE_DIR="$kernel" \
    -DASTIA_WIFI_INCLUDE_DIR="$wifi_include" \
    -DARCH="$arch" \
    -DASTIA_BUILD_TESTS=OFF \
    -DCMAKE_CXX_COMPILER="$cxx" \
    -DCMAKE_LINKER="$ld"

cmake --build "$build" --target rtl8188cu_module --parallel \
    "${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)}"

cp "$build/rtl8188cu/rtl8188cu.km" "$out/rtl8188cu.km"

echo "built rtl8188cu module: $out/rtl8188cu.km"
