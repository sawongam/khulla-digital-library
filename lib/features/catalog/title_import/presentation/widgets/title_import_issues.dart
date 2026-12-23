// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:async';

import 'package:khulla/core/feedback/app_toast.dart';
import 'package:khulla/core/files/save_csv_file.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/presentation/title_import_labels.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// The rows the import skips or cannot read in full, by row number.
///
/// Shows the first few; the whole list can be saved to work through beside
/// the spreadsheet.
class TitleImportIssues extends StatelessWidget {
  const TitleImportIssues({required this.issues, super.key});

  final List<TitleImportIssue> issues;

  static const int _shown = 8;

  Future<void> _save(BuildContext context) async {
    final l10n = context.l10n;
    final saved = await saveCsvFile(
      filename: '${l10n.titleImportIssuesFilename}.csv',
      header: [
        l10n.titleImportIssuesColumnRow,
        l10n.titleImportIssuesColumnProblem,
      ],
      rows: [
        for (final issue in issues) ['${issue.rowNumber}', issue.label(l10n)],
      ],
    );
    if (saved == null || !context.mounted) return;
    AppToast.success(
      context,
      message: l10n.commonExportedRows(issues.length),
      description: saved.path,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return AppFormSection(
      title: l10n.titleImportIssuesHeading,
      description: l10n.titleImportIssuesBody,
      children: [
        for (final issue in issues.take(_shown))
          AppDetailRow(
            label: l10n.titleImportIssueRow('${issue.rowNumber}'),
            labelWidth: 80,
            child: Text(
              issue.label(l10n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall,
            ),
          ),
        if (issues.length > _shown)
          Text(
            l10n.titleImportIssuesMore(issues.length - _shown),
            style: muted,
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            onPressed: () => unawaited(_save(context)),
            child: Text(l10n.titleImportIssuesExport),
          ),
        ),
      ],
    );
  }
}
