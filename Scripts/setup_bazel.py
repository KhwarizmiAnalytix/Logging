# SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

"""Build, test, package, and collect coverage for Logging with Bazel."""

import sys

from helpers.bazel import dispatch

if __name__ == "__main__":
    sys.exit(dispatch(sys.argv[1:]))
