// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// How much the import will add and skip.
///
/// Sits above the column pickers so it answers each choice as it is made,
/// and so nobody reaches the import button without passing the skipped rows.
class TitleImportTotals extends StatelessWidget {
  const TitleImportTotals({required this.plan, super.key});

  final TitleImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppStatStrip(
      compactColumns: 3,
      mediumColumns: 3,
      expandedColumns: 3,
      largeColumns: 3,
      tiles: [
        AppStatTile(
          label: l10n.titleImportStatTitles,
          value: '${plan.newTitleCount}',
        ),
        AppStatTile(
          label: l10n.titleImportStatCopies,
          value: '${plan.copyCount}',
        ),
        AppStatTile(
          label: l10n.titleImportStatSkipped,
          value: '${plan.skippedRowCount}',
        ),
      ],
    );
  }
}
