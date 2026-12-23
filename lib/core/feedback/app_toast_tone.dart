// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

/// What an `AppToast` reports, which picks its glyph and status colour.
enum AppToastTone {
  /// A neutral notice.
  info,

  /// Something the person did worked, where the screen cannot show it.
  success,

  /// Something worked only in part, or needs attention soon.
  warning,

  /// A write failed. The common case - see `DESIGN.md`.
  error,
}
