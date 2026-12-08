// SPDX-FileCopyrightText: Copyright (c) 2025-2026 XSigma
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 OR LicenseRef-Commercial

#ifndef LOGGING_COMMON_LOGGING_POINTER_H
#define LOGGING_COMMON_LOGGING_POINTER_H

/*
 * Logging library — shared-pointer aliases (standalone; mirrors Core common/pointer.h).
 */

#include <memory>

namespace logging
{
template <typename T> using ptr_const = std::shared_ptr<const T>;

template <typename T> using ptr_mutable = std::shared_ptr<T>;

template <typename T> using ptr_unique_const = std::unique_ptr<const T>;

template <typename T> using ptr_unique_mutable = std::unique_ptr<T>;

namespace util
{
template <typename T, typename... Args> std::shared_ptr<const T> make_ptr_const(Args&&... args)
{
    return std::make_shared<const T>(std::forward<Args>(args)...);
}

template <typename T, typename... Args> std::shared_ptr<T> make_ptr_mutable(Args&&... args)
{
    return std::make_shared<T>(std::forward<Args>(args)...);
}

template <typename T, typename... Args>
std::unique_ptr<const T> make_ptr_unique_const(Args&&... args)
{
    return std::make_unique<const T>(std::forward<Args>(args)...);
}

template <typename T, typename... Args> std::unique_ptr<T> make_ptr_unique_mutable(Args&&... args)
{
    return std::make_unique<T>(std::forward<Args>(args)...);
}

template <typename T, typename... Args> std::shared_ptr<T> make_shared(Args&&... args)
{
    return std::make_shared<T>(std::forward<Args>(args)...);
}

template <typename T, typename... Args> std::unique_ptr<T> make_unique(Args&&... args)
{
    return std::make_unique<T>(std::forward<Args>(args)...);
}
}  // namespace util
}  // namespace logging
#endif  // LOGGING_COMMON_LOGGING_POINTER_H
