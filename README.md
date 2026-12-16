# Logging

[![CI](https://github.com/KhwarizmiAnalytix/Logging/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/KhwarizmiAnalytix/Logging/actions/workflows/ci.yml)
[![Toolchains](https://github.com/KhwarizmiAnalytix/Logging/actions/workflows/toolchains.yml/badge.svg?branch=main)](https://github.com/KhwarizmiAnalytix/Logging/actions/workflows/toolchains.yml)
[![Coverage](https://codecov.io/gh/KhwarizmiAnalytix/Logging/branch/main/graph/badge.svg)](https://app.codecov.io/gh/KhwarizmiAnalytix/Logging)
[![C++20](https://img.shields.io/badge/C%2B%2B-20-blue.svg)](CMakeLists.txt)
[![Platforms: Linux, macOS, Windows](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-lightgrey.svg)](https://github.com/KhwarizmiAnalytix/Logging/actions/workflows/ci.yml)
[![License: noncommercial or commercial](https://img.shields.io/badge/license-noncommercial%20%2F%20commercial-blue.svg)](LICENSE)

[Quick start](#quick-start) · [Documentation](docs) · [Examples](Examples) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Issues](https://github.com/KhwarizmiAnalytix/Logging/issues)

C++ text logging with compile-time selection of **Loguru** (default),
**spdlog**, **glog**, or a **native** implementation. The library includes
verbosity filtering, lazy macro arguments, scopes, callbacks, exceptions,
and backtrace utilities. Dependencies are vendored under `ThirdParty/`.

The backends share a public facade but differ in behavior. Start with the
[design documentation](docs/logging_design.md) for the current architecture, backend
comparison, review findings, and proposed refactoring.

## Quick start

Embed the repository in a CMake project:

```cmake
add_subdirectory(Logging)
target_link_libraries(MyApp PRIVATE Logging::Logging)
```

The current installation rules do not generate a complete CMake config package;
`find_package(Logging CONFIG REQUIRED)` is not yet a supported standalone
installation path.

```cpp
#include "include/logging.h"

int main()
{
    logging::logger::set_enable_unsafe_signal_handler(false);
    logging::logger::init();
    logging::logger::set_stderr_verbosity(
        logging::logger_verbosity_enum::VERBOSITY_INFO);
    logging::logger::log_to_file("app.log",
        logging::logger::file_mode::append,
        logging::logger_verbosity_enum::VERBOSITY_INFO);

    LOGGING_LOG_INFO("Application started with {} threads", 4);
    LOGGING_LOG_WARNING("Retry attempt {}", 1);
    LOGGING_LOG_DEBUG(INFO, "Only emitted in a debug build");

    logging::logger::flush();
    logging::logger::end_log_to_file("app.log");
    return 0;
}
```

Configure signals and initialization during serialized startup. Logging can
work before explicit initialization on some backends; `init()` also controls
backend startup behavior and optional signal installation.

## Public API

| API | Behavior |
|-----|----------|
| `LOGGING_LOG_INFO`, `LOGGING_LOG_WARNING`, `LOGGING_LOG_ERROR` | Format and emit when verbosity passes the cutoff |
| `LOGGING_LOG(INFO, ...)` | Generic named-verbosity macro |
| `LOGGING_LOG_DEBUG(INFO, ...)` | Same operation, removed under `NDEBUG` |
| `LOGGING_LOG_IF(INFO, condition, ...)` | Conditional logging with a named verbosity |
| `LOGGING_VLOG_IF(1, condition, ...)` | Conditional logging with numeric verbosity |
| `LOGGING_LOG_SCOPE_FUNCTION(INFO)` | Function scope entry/exit using RAII |
| `LOGGING_LOG_START_SCOPE(INFO, "id")`, `LOGGING_LOG_END_SCOPE("id")` | Manual named scopes |
| `LOGGING_LOG_FATAL(...)` | Aborts if dispatched; currently suppressed by an OFF macro cutoff |
| `LOGGING_THROW("message {}", value)` | Throws `logging::runtime_error` or logs and aborts, depending on exception mode |
| `LOGGING_CHECK(condition, ...)` | Uses the same throw/abort policy when the condition fails |
| `LOGGING_THROW_VALUE`, `LOGGING_THROW_INDEX`, `LOGGING_THROW_LOGIC` | Throw `logging::value_error`, `logging::index_error` or `logging::logic_error` with the same policy |
| `LOGGING_CHECK_VALUE(condition, "message {}", value)` | Throws `logging::value_error` with the message only, for values a caller supplied |

Every thrown type is a `logging::exception` and also the standard exception
for its category: `runtime_error` is a `std::runtime_error`, `value_error` a
`std::invalid_argument`, `index_error` a `std::out_of_range` and
`logic_error` a `std::logic_error`. Callers, other libraries and language
bindings can catch either. `category()` keeps the finer category.
`logging::exception` itself does not derive from `std::exception`, so a
thrown object has a single `std::exception` base.

The numeric levels are FATAL (-3), ERROR (-2), WARNING (-1), INFO (0), and
TRACE/MAX (9), plus OFF (-9) and INVALID (-10) control values. Lower values
are more severe; messages pass when `verbosity <= cutoff`. DEBUG is a
build-mode macro guard, not an enum value.

Public formatting converts arguments to strings before calling fmt or
std-format. Use `{}` substitutions; general numeric format specifiers and
compile-time format checking are not provided. Disabled logging macros avoid
format-argument evaluation, but still query the cutoff.

`logger::Message` owns its strings. Callbacks receive
`void handler(void* user_data, const logger::Message&)` and must copy fields
to retain them. Current callback lifetime/reentrancy limitations and glog's
unsupported callback behavior are documented in the
[architecture review](docs/logging_design.md#current-architecture-and-review).

Backtraces are available through `include/logger/back_trace.h` and exception
construction. Ordinary log records do not automatically capture a stack.

## Configuration and backend selection

```sh
cmake -S . -B build -DLOGGING_BACKEND=NATIVE
cmake --build build
ctest --test-dir build --output-on-failure
```

Use `LOGURU`, `SPDLOG`, `GLOG`, or `NATIVE`; unknown values fail configuration.
Selection is a build-time choice. Each build defines exactly one
`LOGGING_HAS_*` backend macro to 1 and the others to 0.

| CMake variable | Default | Purpose |
|----------------|---------|---------|
| `LOGGING_BACKEND` | `LOGURU` | Select backend |
| `LOGGING_CXX_STANDARD` | `20` | Minimum C++ standard; choose `20` or `23` |
| `LOGGING_ENABLE_CXA_DEMANGLE` | Toolchain-dependent | Symbol demangling |
| `LOGGING_ENABLE_PORTABLE_FLOAT_FORMAT` | OFF | Floating-point conversion fallback |
| `LOGGING_FORMAT_USE_STD` | OFF | Select std-format in string utilities; requires C++20 library support |
| `LOGGING_DEFAULT_EXCEPTION_MODE` | `THROW` | `THROW` or `LOG_FATAL` |
| `LOGGING_ENABLE_TESTING` | ON | Build tests |
| `LOGGING_ENABLE_GTEST` | ON | GoogleTest support |
| `LOGGING_ENABLE_BENCHMARK` | ON | Build benchmarks |

The native backend still uses fmt internally. Selecting std-format does not
remove all fmt dependencies. CMake requires version 3.16 or later; see the
[build file](CMakeLists.txt) for toolchain checks and additional options.

`LOGGING_EXCEPTION_MODE=THROW` or `LOGGING_EXCEPTION_MODE=LOG_FATAL` overrides
the compiled default when the exception mode is first read. Calling
`logging::set_exception_mode(...)` initializes/updates the runtime mode.

Bazel selection uses a define:

```sh
bazel build //:Logging --define=logging_backend=native
bazel test //... --define=logging_backend=native --test_output=errors
```

Bazel uses the registry glog 0.7.1 package with gflags; CMake uses the vendored
glog configuration with `WITH_GFLAGS=OFF`. All four Bazel backends are covered
by CI. Initialize submodules with `git submodule update --init --recursive`.

`MODULE.bazel.lock` belongs in version control. Normal commands use strict lock
checking; after changing dependencies or the vendor extension, refresh it with
`bazel query 'deps(//:Logging)' --lockfile_mode=update`. The extension records
labels and resolves submodule paths at fetch time, so the lockfile can move
between checkouts.

Build an installation with `bazel build //:logging_pkg_tar`, or stage it with
`bazel run //:install -- --destdir=/some/prefix`. Packages include magic_enum
headers, the selected library, and any static backend dependencies. A relocated
installation supports `find_package(Logging CONFIG REQUIRED)` and the
`Logging::Logging` target. `--define=build_shared_libs=true` produces a shared
library and makes the Bazel `//:Logging` target link consumers to that library.
Select C++23 with `--define=logging_cxx_standard=23`; C++20 is the default.

Verify a tarball independently of the source tree:

```sh
python Testing/Bazel/verify_integration.py --package bazel-bin/logging_pkg_tar.tar
```

Consult [CONTRIBUTING.md](CONTRIBUTING.md) for local checks.

## Design and validation

The current [CI workflow](.github/workflows/ci.yml) configures CMake tests for
all four backends on Linux, macOS, and Windows. Bazel jobs also exercise all
four backends with static and shared linkage, relocated installed consumers,
and Linux/macOS Clang coverage. ASan/UBSan jobs use Loguru; this is not full
concurrency coverage.

- [Logging design](docs/logging_design.md) — architecture, contracts, and compatibility
- [Detailed implementation phases](docs/logging_design.md#implementation-phases)
- [Verification strategy](docs/logging_design.md#verification-strategy)
- [Contribution guide](CONTRIBUTING.md) and [license](LICENSE)

### Reproducing CI with the setup helper

CI and local builds use the documented dotted actions and named options from
`python Scripts/setup.py --help`:

```sh
python Scripts/setup.py config.build.test.release.ninja.clang --build-dir build
python Scripts/setup.py install.release --build-dir build --install-prefix install
python Scripts/setup.py config.build.test --build-dir build-debug --compiler clang-cl --build-type Debug --testing on --benchmark off
```

Only declared options are accepted. Tool commands, raw build-system arguments,
and a `--` argument separator are rejected. Paths, backend selections, GPU
architectures, test filters, and installation settings have named options in
the usage text. `--source-dir` selects a dependency or installed-package consumer
project. `verifycache --build-dir build --target TARGET` checks the launcher and
clean-rebuild cache hits. `verifytoolchain` checks the compiler selected by Ninja.
Run Windows Ninja builds in a Visual Studio developer environment.

Bazel CI uses the same action style and the options listed by
`python Scripts/setup_bazel.py --help`, for example:

```sh
python Scripts/setup_bazel.py build.test --target //Testing/... --compiler default --test-output errors
python Scripts/setup_bazel.py build.test.glog.shared --cxx-standard 23
python Scripts/setup_bazel.py coverage --compiler clang --target //Testing/Cxx:LoggingCxxTests
```

The Bazel helper has one parser for named options and dotted shortcuts. Defaults
are debug mode, the environment's compiler/toolchain, Loguru, static linkage,
and C++20; adding `--target` preserves these defaults. Named options override
dotted settings. `config` analyzes the selected targets without compiling or
cleaning. `clean` uses a normal workspace-scoped Bazel clean. `--output-root`
places Bazel state and convenience links under the selected directory.

Coverage uses fresh test results, instruments project targets, and validates
that the LCOV report has source and line records. Clang collection enables LLVM
instrumentation and exports LCOV inside each test action before sandbox cleanup,
using matching `llvm-profdata`/`llvm-cov` tools. GCC uses Bazel's combined LCOV
report. Collection is supported on Linux/macOS and fails if no usable data is
produced. With
`--output-root DIR`, Clang writes `DIR/links/out/_coverage/logging.lcov`;
`genhtml`, when installed, additionally produces HTML.

## Related projects

- [LinearAlgebra](https://github.com/KhwarizmiAnalytix/LinearAlgebra): dense linear algebra on CPU and GPU
- [Memory](https://github.com/KhwarizmiAnalytix/Memory): CPU and GPU memory allocation
- [Serialization](https://github.com/KhwarizmiAnalytix/Serialization): JSON, XML and binary serialization
- [Vectorization](https://github.com/KhwarizmiAnalytix/Vectorization): vectorized expressions on CPU and GPU

## License

<!-- license:begin (managed by lint-tool license) -->
Dual licensed:

- **Free for noncommercial use**, including research, study and academic work, under [PolyForm-Noncommercial-1.0.0](LICENSE).
- **Commercial use requires a commercial licence** from XSigma: <licensing@xsigma.co.uk>.

Third-party material keeps its own licence.
<!-- license:end -->
