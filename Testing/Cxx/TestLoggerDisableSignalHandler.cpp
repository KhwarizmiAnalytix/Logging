// SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

#include <cstdlib>

#include "include/logger/logger.h"

int main(int /*unused*/, char* /*unused*/[])
{
    logging::logger::set_enable_unsafe_signal_handler(false);
    logging::logger::init();
    abort();
    return 0;
}
