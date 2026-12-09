// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/core/time/calendar_days.dart';

/// How far back "recently" reaches when a list asks what has gone quiet -
/// titles nobody has borrowed, members who have not borrowed.
///
/// A fixed set rather than a free number: weeding the shelves and clearing out
/// the register are decided by the term or the year, and four choices fit in
/// one menu without a date picker.
enum ActivityWindow {
  sixMonths(6),
  oneYear(12),
  twoYears(24),
  threeYears(36);

  ActivityWindow(this.months);

  /// The window's length in calendar months.
  final int months;

  /// The first day inside the window that ends on [today]: anything before
  /// it counts as no recent activity.
  DateTime startFrom(DateTime today) => addCalendarMonths(today, -months);
}
