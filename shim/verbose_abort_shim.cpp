/*
 * Copyright (C) 2026 The Android Open Source Project
 *
 * SPDX-License-Identifier: Apache-2.0
 */

// Provides std::__1::__libcpp_verbose_abort(const char*, ...), which newer
// libc++ versions export but the fox_14.1 recovery libc++ does not. The
// stock MTK binaries in recovery/root/vendor reference exactly this symbol
// (verified: it is the only missing libc++ symbol across KeyMint, Gatekeeper,
// the boot service and libkeymint). Semantics match upstream libc++: print
// the formatted message to stderr, then abort.

#include <cstdarg>
#include <cstdio>
#include <cstdlib>

namespace std {
namespace __1 {

__attribute__((noreturn)) void __libcpp_verbose_abort(const char* format, ...) {
    if (format != nullptr) {
        va_list ap;
        va_start(ap, format);
        vfprintf(stderr, format, ap);
        va_end(ap);
        fputc('\n', stderr);
    }
    abort();
}

}  // namespace __1
}  // namespace std
