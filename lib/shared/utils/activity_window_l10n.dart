// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/l10n/l10n.dart';
import 'package:khulla/shared/domain/activity_window.dart';

extension ActivityWindowL10n on ActivityWindow {
  /// The window's length as a menu choice and inside a chip's sentence -
  /// "1 year".
  String label(AppLocalizations l10n) => switch (this) {
    ActivityWindow.sixMonths => l10n.activityWindowSixMonths,
    ActivityWindow.oneYear => l10n.activityWindowOneYear,
    ActivityWindow.twoYears => l10n.activityWindowTwoYears,
    ActivityWindow.threeYears => l10n.activityWindowThreeYears,
  };
}
