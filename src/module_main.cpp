#include <astia/core/task.hpp>
#include <astia/log.hpp>
#include <astia/module.hpp>

#include "driver.hpp"

namespace {
    using logs = astia::log::context<"rtl8188cu">;
} // namespace

astia::core::task<void> module_main() {
    logs::info("enter");
    astia::log::flush();

    if (!co_await astia::rtl8188cu::init()) {
        logs::error("driver registration failed");
        astia::log::flush();

        co_return astia::error_t::eio;
    }

    logs::info("driver registered");
    astia::log::flush();

    co_return astia::error_t::enone;
}
