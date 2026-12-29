# astiamod-rtl8188cu - Realtek RTL8188CU/RTL8192CU USB Wi-Fi driver module.
#
# The kernel build picks this checkout up through ASTIA_EXTERNAL_MODULE_REPOS
# (or as a sibling astiamod-* checkout).  Standalone builds need an Astia
# kernel source tree and astiamod-wifi (or ASTIA_WIFI_INCLUDE_DIR pointing at
# its src/include).

cmake_minimum_required(VERSION 3.20)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(astiamod_rtl8188cu LANGUAGES CXX)
endif()

if(NOT DEFINED ASTIA_KERNEL_SOURCE_DIR)
    get_filename_component(
            ASTIA_KERNEL_SOURCE_DIR
            "${CMAKE_CURRENT_SOURCE_DIR}/../astiakrn" ABSOLUTE)
endif()

if(NOT DEFINED ARCH)
    set(ARCH x86_64)
endif()

if(NOT DEFINED ASTIA_ARCH_INCLUDE_DIR)
    set(ASTIA_ARCH_INCLUDE_DIR
            ${ASTIA_KERNEL_SOURCE_DIR}/include/arch/${ARCH})
endif()

if(NOT COMMAND astia_add_host_unit)
    include(${ASTIA_KERNEL_SOURCE_DIR}/cmake/AstiaCompile.cmake)
endif()

if(NOT COMMAND astia_add_test_label)
    include(${ASTIA_KERNEL_SOURCE_DIR}/cmake/AstiaCTest.cmake)
endif()

if(ASTIA_BUILD_TESTS)
    enable_testing()
endif()

add_subdirectory(rtl8188cu)
