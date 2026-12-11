/*
 * Copyright (C) 2026 The Android Open Source Project
 *
 * SPDX-License-Identifier: Apache-2.0
 */

// No-op AIBinder_Class_setTransactionCodeToFunctionNameMap for fox_14.1's
// libbinder_ndk, which predates the API. The function only records
// transaction code names for binder tracing; ignoring the registration
// has no functional effect. Signature follows the upstream NDK header:
//   void AIBinder_Class_setTransactionCodeToFunctionNameMap(
//       AIBinder_Class* clazz, const ATransactionCodeToFunctionNameMap* map);

struct AIBinder_Class;
struct ATransactionCodeToFunctionNameMap;

extern "C" void AIBinder_Class_setTransactionCodeToFunctionNameMap(
        AIBinder_Class* /*clazz*/, const ATransactionCodeToFunctionNameMap* /*map*/) {}
