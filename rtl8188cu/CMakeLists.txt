# RTL8188CU/RTL8192CU USB Wi-Fi driver module.

get_filename_component(ASTIA_RTL8188CU_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../src" ABSOLUTE)
get_filename_component(ASTIA_RTL8188CU_TESTS_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../tests" ABSOLUTE)

if(NOT DEFINED ASTIA_WIFI_INCLUDE_DIR)
    get_filename_component(_astia_wifi_include
            "${CMAKE_CURRENT_SOURCE_DIR}/../../astiamod-wifi/src/include"
            ABSOLUTE)
    if(EXISTS "${_astia_wifi_include}/wifi.hpp")
        set(ASTIA_WIFI_INCLUDE_DIR "${_astia_wifi_include}")
    endif()
endif()
if(NOT DEFINED ASTIA_WIFI_INCLUDE_DIR OR
   NOT EXISTS "${ASTIA_WIFI_INCLUDE_DIR}/wifi.hpp")
    message(FATAL_ERROR
            "Astia: wifi.hpp not found; set ASTIA_WIFI_INCLUDE_DIR to "
            "astiamod-wifi/src/include")
endif()

set(ASTIA_RTL8188CU_SOURCES
        chip.cpp
        efuse.cpp
        firmware.cpp
        mac_init.cpp
        phy_init.cpp
        transport.cpp
        usb_data.cpp
        loader.cpp
        driver.cpp
        module_main.cpp)

set(ASTIA_RTL8188CU_LOCAL_HEADERS
        ${ASTIA_RTL8188CU_SOURCE_DIR}/driver.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/chip.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/efuse.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/firmware.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/loader.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/mac_init.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/phy_init.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/phy_tables.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/transport.hpp
        ${ASTIA_RTL8188CU_SOURCE_DIR}/usb_data.hpp)

set(ASTIA_RTL8188CU_ABI_HEADERS
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/api/errno.h
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/api/wifi.h
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/arch/cpu.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/arch/timer.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/common.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/core/task.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/di/context.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/error.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/hw/driver.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/hw/usb.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/log.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/mm/dma_buffer.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/mm/heap.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/module.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/span.hpp
        ${ASTIA_WIFI_INCLUDE_DIR}/wifi.hpp)

set(ASTIA_RTL8188CU_OBJECT ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu.km)
set(ASTIA_RTL8188CU_OBJECTS)

foreach(_astia_rtl8188cu_source IN LISTS ASTIA_RTL8188CU_SOURCES)
    get_filename_component(_astia_rtl8188cu_name
            ${_astia_rtl8188cu_source} NAME_WE)
    set(_astia_rtl8188cu_object
            ${CMAKE_CURRENT_BINARY_DIR}/${_astia_rtl8188cu_name}.module.o)
    astia_add_module_object(
            OUTPUT ${_astia_rtl8188cu_object}
            SOURCE ${ASTIA_RTL8188CU_SOURCE_DIR}/${_astia_rtl8188cu_source}
            COMPILE_OPTIONS
                    -std=c++20 -O2
                    -ffreestanding -fno-builtin -fno-pic -fno-pie
                    -fno-exceptions -fno-rtti -fno-threadsafe-statics
                    -fno-stack-protector -fno-omit-frame-pointer -mno-red-zone
                    -mcmodel=large -fno-asynchronous-unwind-tables
                    -fno-use-cxa-atexit -DASTIA_MODULE_ET_REL=1
                    -Wall -Wextra -Werror -pedantic
                    -I${ASTIA_KERNEL_SOURCE_DIR}/include
                    -I${ASTIA_ARCH_INCLUDE_DIR}
                    -I${ASTIA_RTL8188CU_SOURCE_DIR}
                    -I${ASTIA_WIFI_INCLUDE_DIR}
            DEPENDS ${ASTIA_RTL8188CU_ABI_HEADERS}
                    ${ASTIA_RTL8188CU_LOCAL_HEADERS}
            COMMENT "Compiling RTL8188CU module ${_astia_rtl8188cu_source}")
    list(APPEND ASTIA_RTL8188CU_OBJECTS ${_astia_rtl8188cu_object})
endforeach()

add_custom_command(
        OUTPUT ${ASTIA_RTL8188CU_OBJECT}
        COMMAND ${CMAKE_LINKER} -r ${ASTIA_RTL8188CU_OBJECTS}
                -o ${ASTIA_RTL8188CU_OBJECT}
        DEPENDS ${ASTIA_RTL8188CU_OBJECTS}
        COMMENT "Linking RTL8188CU loadable module"
        VERBATIM)

add_custom_target(rtl8188cu_module ALL DEPENDS ${ASTIA_RTL8188CU_OBJECT})

set(ASTIA_RTL8188CU_CHIP_UNIT ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_chip_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_CHIP_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/chip_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/chip.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/chip.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp)
add_custom_target(rtl8188cu_chip_unit_target ALL DEPENDS ${ASTIA_RTL8188CU_CHIP_UNIT})

set(ASTIA_RTL8188CU_FIRMWARE_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_firmware_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_FIRMWARE_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/firmware_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/firmware.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/firmware.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp)
add_custom_target(rtl8188cu_firmware_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_FIRMWARE_UNIT})

set(ASTIA_RTL8188CU_LOADER_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_loader_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_LOADER_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/loader_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/loader.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/firmware.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/loader.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/firmware.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/transport.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp
                ${ASTIA_RTL8188CU_TESTS_DIR}/fake_register_io.hpp)
add_custom_target(rtl8188cu_loader_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_LOADER_UNIT})

set(ASTIA_RTL8188CU_MAC_INIT_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_mac_init_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_MAC_INIT_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/mac_init_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/mac_init.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/chip.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/mac_init.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/chip.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/transport.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp
                ${ASTIA_RTL8188CU_TESTS_DIR}/fake_register_io.hpp)
add_custom_target(rtl8188cu_mac_init_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_MAC_INIT_UNIT})

set(ASTIA_RTL8188CU_PHY_INIT_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_phy_init_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_PHY_INIT_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/phy_init_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/phy_init.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/phy_init.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/phy_tables.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/transport.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp
                ${ASTIA_RTL8188CU_TESTS_DIR}/fake_register_io.hpp)
add_custom_target(rtl8188cu_phy_init_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_PHY_INIT_UNIT})

set(ASTIA_RTL8188CU_EFUSE_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_efuse_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_EFUSE_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/efuse_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/efuse.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/efuse.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/transport.hpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/registers.hpp
                ${ASTIA_RTL8188CU_TESTS_DIR}/fake_register_io.hpp)
add_custom_target(rtl8188cu_efuse_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_EFUSE_UNIT})

set(ASTIA_RTL8188CU_USB_DATA_UNIT
        ${CMAKE_CURRENT_BINARY_DIR}/rtl8188cu_usb_data_unit)
astia_add_host_unit(
        OUTPUT ${ASTIA_RTL8188CU_USB_DATA_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_RTL8188CU_SOURCE_DIR}
        SOURCES ${ASTIA_RTL8188CU_TESTS_DIR}/usb_data_test.cpp
                ${ASTIA_RTL8188CU_SOURCE_DIR}/usb_data.cpp
        DEPENDS ${ASTIA_RTL8188CU_SOURCE_DIR}/usb_data.hpp)
add_custom_target(rtl8188cu_usb_data_unit_target ALL
        DEPENDS ${ASTIA_RTL8188CU_USB_DATA_UNIT})

if(ASTIA_BUILD_TESTS)
    add_test(NAME rtl8188cu_chip_unit COMMAND ${ASTIA_RTL8188CU_CHIP_UNIT})
    astia_add_test_label(rtl8188cu_chip_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_chip_unit "sanitizer-host")

    add_test(NAME rtl8188cu_firmware_unit
            COMMAND ${ASTIA_RTL8188CU_FIRMWARE_UNIT})
    astia_add_test_label(rtl8188cu_firmware_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_firmware_unit "sanitizer-host")

    add_test(NAME rtl8188cu_loader_unit COMMAND ${ASTIA_RTL8188CU_LOADER_UNIT})
    astia_add_test_label(rtl8188cu_loader_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_loader_unit "sanitizer-host")

    add_test(NAME rtl8188cu_mac_init_unit
            COMMAND ${ASTIA_RTL8188CU_MAC_INIT_UNIT})
    astia_add_test_label(rtl8188cu_mac_init_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_mac_init_unit "sanitizer-host")

    add_test(NAME rtl8188cu_phy_init_unit
            COMMAND ${ASTIA_RTL8188CU_PHY_INIT_UNIT})
    astia_add_test_label(rtl8188cu_phy_init_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_phy_init_unit "sanitizer-host")

    add_test(NAME rtl8188cu_efuse_unit COMMAND ${ASTIA_RTL8188CU_EFUSE_UNIT})
    astia_add_test_label(rtl8188cu_efuse_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_efuse_unit "sanitizer-host")

    add_test(NAME rtl8188cu_usb_data_unit
            COMMAND ${ASTIA_RTL8188CU_USB_DATA_UNIT})
    astia_add_test_label(rtl8188cu_usb_data_unit
            "module;rtl8188cu;host;deterministic")
    astia_add_test_label(rtl8188cu_usb_data_unit "sanitizer-host")
endif()
