// SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

// Implementation lives in loguru_backend.h: LoguruBackend must be a complete,
// nameable type in backend.h (included by factory.cpp and logger.cpp) so the
// backend is selected via a compile-time type alias, not a runtime vtable.
#include "include/backend/loguru_backend.h"
