# SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

# =============================================================================
# Logging — test dependency resolution (standalone + embedded)
# =============================================================================
# Resolves Google Test and Google Benchmark without requiring an XSigma tree.
#
# fmt / loguru / glog / spdlog / magic_enum are intentionally NOT handled here:
# they are set up by this repo's CMakeLists.txt "Third-party dependencies"
# section via add_third_party_library() (Cmake/third_party_helpers.cmake), which
# resolves them from this repo's nested ThirdParty/ submodules (standalone) or
# from the host's third-party root (embedded in XSigma).
# =============================================================================

include_guard(GLOBAL)

include(third_party_helpers)

# CMAKE_CURRENT_LIST_DIR = this file's directory (<repo>/Cmake) regardless of
# the including directory's scope.
get_filename_component(
  _logging_repo_root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE
)
set(LOGGING_THIRD_PARTY_DIR "${_logging_repo_root}/ThirdParty"
    CACHE PATH "Root of Logging's bundled third-party sources"
)

# -----------------------------------------------------------------------------
# logging_setup_gtest: Google Test for the test suite
# -----------------------------------------------------------------------------
function(logging_setup_gtest)
  if(TARGET gtest_main OR TARGET GTest::gtest_main)
    # Fall through to alias normalization below.
  elseif(COMMAND xsigma_add_googletest)
    # Embedded in XSigma: reuse the host's googletest wiring.
    xsigma_add_googletest()
  elseif(EXISTS "${LOGGING_THIRD_PARTY_DIR}/googletest/CMakeLists.txt")
    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
    set(BUILD_GMOCK OFF CACHE BOOL "" FORCE)
    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
    add_subdirectory(
      "${LOGGING_THIRD_PARTY_DIR}/googletest"
      "${CMAKE_BINARY_DIR}/ThirdParty/googletest_build" EXCLUDE_FROM_ALL
    )
  else()
    include(FetchContent)
    FetchContent_Declare(
      googletest GIT_REPOSITORY https://github.com/google/googletest.git
      GIT_TAG v1.18.0
    )
    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
    set(BUILD_GMOCK OFF CACHE BOOL "" FORCE)
    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(googletest)
  endif()
  if(TARGET gtest AND NOT TARGET GTest::gtest)
    add_library(GTest::gtest ALIAS gtest)
  endif()
  if(TARGET gtest_main AND NOT TARGET GTest::gtest_main)
    add_library(GTest::gtest_main ALIAS gtest_main)
  endif()
  # XSigma-style namespaced aliases used by this repo's test targets.
  _create_third_party_interface_targets(
    "Gtest::gtest=GTest::gtest|gtest"
    "Gtest::gtest_main=GTest::gtest_main|gtest_main"
  )
endfunction()

# -----------------------------------------------------------------------------
# logging_setup_benchmark: Google Benchmark for micro-benchmarks
# -----------------------------------------------------------------------------
function(logging_setup_benchmark)
  if(TARGET benchmark OR TARGET benchmark::benchmark)
    return()
  endif()
  # Prefer the vendored submodule (pinned commit, known-good): some system
  # benchmark packages (e.g. static Homebrew archives) mislink/crash when
  # consumed via an IMPORTED target with a different toolchain.
  set(_bench_src "")
  if(EXISTS "${LOGGING_THIRD_PARTY_DIR}/benchmark/CMakeLists.txt")
    set(_bench_src "${LOGGING_THIRD_PARTY_DIR}/benchmark")
  elseif(LOGGING_ENABLE_EXTERNAL)
    find_package(benchmark QUIET)
    if(benchmark_FOUND)
      message(STATUS "Found external Google Benchmark")
      return()
    endif()
  endif()
  if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    string(APPEND CMAKE_CXX_FLAGS " -Wno-c2y-extensions")
  endif()
  if(NOT DEFINED HAVE_STD_REGEX)
    set(HAVE_STD_REGEX 1 CACHE INTERNAL "")
  endif()
  set(BENCHMARK_ENABLE_TESTING OFF CACHE BOOL "Disable benchmark tests" FORCE)
  set(BENCHMARK_ENABLE_EXCEPTIONS ON CACHE BOOL "Enable benchmark exceptions"
                                           FORCE
  )
  set(BENCHMARK_ENABLE_LTO OFF CACHE BOOL "Disable benchmark LTO" FORCE)
  set(BENCHMARK_USE_LIBCXX OFF CACHE BOOL "Disable benchmark libcxx" FORCE)
  set(BENCHMARK_ENABLE_WERROR OFF CACHE BOOL "Disable benchmark werror" FORCE)
  set(BENCHMARK_FORCE_WERROR OFF CACHE BOOL "Disable benchmark force werror"
                                       FORCE
  )
  set(BENCHMARK_ENABLE_INSTALL OFF CACHE BOOL "Disable benchmark install" FORCE)
  set(BENCHMARK_INSTALL_DOCS OFF CACHE BOOL "Disable benchmark docs install"
                                       FORCE
  )
  set(BENCHMARK_ENABLE_DOXYGEN OFF CACHE BOOL "Disable benchmark doxygen" FORCE)
  set(BENCHMARK_ENABLE_GTEST_TESTS OFF
      CACHE BOOL "Disable benchmark gtest tests" FORCE
  )
  set(BENCHMARK_USE_BUNDLED_GTEST OFF
      CACHE BOOL "Don't use bundled gtest for benchmark" FORCE
  )
  set(BENCHMARK_DOWNLOAD_DEPENDENCIES OFF
      CACHE BOOL "Don't download dependencies" FORCE
  )
  if(_bench_src)
    add_subdirectory(
      "${_bench_src}" "${CMAKE_BINARY_DIR}/ThirdParty/benchmark_build"
      EXCLUDE_FROM_ALL
    )
  else()
    include(FetchContent)
    FetchContent_Declare(
      benchmark GIT_REPOSITORY https://github.com/google/benchmark.git
      GIT_TAG v1.9.5
    )
    FetchContent_MakeAvailable(benchmark)
  endif()
  _set_third_party_folder_properties(
    "benchmark" "${CMAKE_BINARY_DIR}/ThirdParty/benchmark_build"
  )
endfunction()
