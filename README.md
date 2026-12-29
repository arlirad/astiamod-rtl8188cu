# astiamod-rtl8188cu

Realtek RTL8188CU/RTL8192CU USB Wi-Fi driver for Astia.

The driver binds the USB function (`0bda:8176`) through the Astia USB host,
brings the chip up (power-on, firmware, MAC/BB/RF), and registers its radio
with the Wi-Fi control plane in
[astiamod-wifi](https://github.com/arlirad/astiamod-wifi).  Its module
dependencies are `wifi`, `usb`, and the network stack (`eth`, `ip`, `udp`,
`tcp`).

## Building

As part of an Astia build alongside `astiamod-wifi` (auto-discovered sibling
checkouts, or explicit):

    cmake -S <astia> -B build \
          -DASTIA_EXTERNAL_MODULE_REPOS="$PWD;$PWD/../astiamod-wifi"

Standalone against an Astia kernel checkout and an `astiamod-wifi` checkout:

    ASTIA_KERNEL_SOURCE_DIR=../astiakrn \
    ASTIA_WIFI_INCLUDE_DIR=../astiamod-wifi/src/include ./build.sh

Override `ASTIA_WIFI_INCLUDE_DIR` when `astiamod-wifi` is not a sibling
checkout.  The module needs `src/include/wifi.hpp` from `astiamod-wifi` for
the driver-facing radio API.

Host unit tests:

    ASTIA_KERNEL_SOURCE_DIR=../astiakrn tests/host.sh

## Firmware

No firmware is vendored in this repository.  The image must provide:

    /mod/firmware/rtl8192cufw.bin

normally installed by the `firmwarertl8188cu` package (the `modrtl8188cu`
package depends on it).  Without it the module still loads; the driver logs
`firmware missing` and refuses to bind the USB function.

## Layout

- `module.yaml` - devd module manifest
- `rtl8188cu/` - kernel CMake integration
- `src/` - driver, chip/firmware bring-up, EFUSE/PHY code, `module_main.cpp`
- `tests/` - host unit tests
- `tools/gen_phy_tables.py` - PHY table generator
- `docs/STATUS.md` - bring-up record
