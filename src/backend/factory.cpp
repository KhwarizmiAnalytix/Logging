// SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

#include "include/backend/backend.h"

namespace logging
{
namespace backend
{

ActiveBackend& active_backend()
{
    // Function-local static: constructed once, on first use, thread-safe
    // under C++11 magic statics.
    static ActiveBackend instance;
    return instance;
}

}  // namespace backend
}  // namespace logging
