# SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

"""Supported, documented setup options. Arbitrary build-tool flags are rejected."""

from typing import TypedDict


class _RequiredOption(TypedDict):
    name: str
    cache: str
    kind: str


class Option(_RequiredOption, total=False):
    """One named setup option and the CMake cache variable it sets."""

    choices: list[str]


OPTIONS: list[Option] = [
    {"name": "shared", "cache": "BUILD_SHARED_LIBS", "kind": "bool"},
    {
        "name": "compile-commands",
        "cache": "CMAKE_EXPORT_COMPILE_COMMANDS",
        "kind": "bool",
    },
    {
        "name": "install-includedir",
        "cache": "CMAKE_INSTALL_INCLUDEDIR",
        "kind": "string",
    },
    {"name": "install-libdir", "cache": "CMAKE_INSTALL_LIBDIR", "kind": "string"},
    {"name": "prefix-path", "cache": "CMAKE_PREFIX_PATH", "kind": "string"},
    {
        "name": "backend",
        "cache": "LOGGING_BACKEND",
        "kind": "upper-enum",
        "choices": ["NATIVE", "LOGURU", "GLOG", "SPDLOG"],
    },
    {
        "name": "cache-backend",
        "cache": "LOGGING_CACHE_BACKEND",
        "kind": "enum",
        "choices": ["none", "ccache", "sccache", "buildcache"],
    },
    {"name": "cxx-standard", "cache": "LOGGING_CXX_STANDARD", "kind": "string"},
    {
        "name": "exception-mode",
        "cache": "LOGGING_DEFAULT_EXCEPTION_MODE",
        "kind": "string",
    },
    {"name": "benchmark", "cache": "LOGGING_ENABLE_BENCHMARK", "kind": "bool"},
    {"name": "cache", "cache": "LOGGING_ENABLE_CACHE", "kind": "bool"},
    {"name": "clangtidy", "cache": "LOGGING_ENABLE_CLANGTIDY", "kind": "bool"},
    {"name": "coverage", "cache": "LOGGING_ENABLE_COVERAGE", "kind": "bool"},
    {"name": "cxa-demangle", "cache": "LOGGING_ENABLE_CXA_DEMANGLE", "kind": "bool"},
    {"name": "examples", "cache": "LOGGING_ENABLE_EXAMPLES", "kind": "bool"},
    {"name": "fix", "cache": "LOGGING_ENABLE_FIX", "kind": "bool"},
    {"name": "gtest", "cache": "LOGGING_ENABLE_GTEST", "kind": "bool"},
    {"name": "icecc", "cache": "LOGGING_ENABLE_ICECC", "kind": "bool"},
    {"name": "iwyu", "cache": "LOGGING_ENABLE_IWYU", "kind": "bool"},
    {
        "name": "portable-float-format",
        "cache": "LOGGING_ENABLE_PORTABLE_FLOAT_FORMAT",
        "kind": "bool",
    },
    {"name": "sanitizer", "cache": "LOGGING_ENABLE_SANITIZER", "kind": "bool"},
    {"name": "spell", "cache": "LOGGING_ENABLE_SPELL", "kind": "bool"},
    {"name": "testing", "cache": "LOGGING_ENABLE_TESTING", "kind": "bool"},
    {"name": "valgrind", "cache": "LOGGING_ENABLE_VALGRIND", "kind": "bool"},
    {"name": "format-use-std", "cache": "LOGGING_FORMAT_USE_STD", "kind": "string"},
    {"name": "linker-choice", "cache": "LOGGING_LINKER_CHOICE", "kind": "string"},
    {
        "name": "lto-mode",
        "cache": "LOGGING_LTO_MODE",
        "kind": "enum",
        "choices": ["off", "thin", "full", "ipo", "auto"],
    },
    {"name": "sanitizer-types", "cache": "LOGGING_SANITIZER_TYPE", "kind": "string"},
]
