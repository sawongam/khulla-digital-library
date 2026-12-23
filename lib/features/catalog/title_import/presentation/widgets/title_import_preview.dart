// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// The first few books as the import will write them.
class TitleImportPreview extends StatelessWidget {
  const TitleImportPreview({required this.plan, super.key});

  final TitleImportPlan plan;

  /// Enough to see that the columns landed in the right places.
  static const int _sampleSize = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    Widget cell(String value, [TextStyle? style]) => Text(
      value.isEmpty ? '-' : value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    return AppFormSection(
      title: l10n.titleImportPreviewHeading,
      description: plan.isEmpty
          ? l10n.titleImportNothing
          : l10n.titleImportPreviewBody,
      children: [
        if (!plan.isEmpty)
          AppTable<TitleImportDraft>(
            items: plan.titles.take(_sampleSize).toList(),
            columns: [
              AppTableColumn(
                id: 'title',
                label: l10n.titleImportFieldTitle,
                flex: 3,
                cellBuilder: (_, draft) => cell(draft.title),
              ),
              AppTableColumn(
                id: 'author',
                label: l10n.titleImportFieldAuthor,
                flex: 2,
                cellBuilder: (_, draft) => cell(draft.author, muted),
              ),
              AppTableColumn(
                id: 'isbn',
                label: l10n.titleImportFieldIsbn,
                flex: 2,
                showFrom: FormFactor.medium,
                cellBuilder: (_, draft) => cell(draft.isbn ?? '', muted),
              ),
              AppTableColumn(
                id: 'shelf',
                label: l10n.titleImportFieldShelf,
                flex: 2,
                showFrom: FormFactor.medium,
                cellBuilder: (_, draft) => cell(draft.shelf ?? '', muted),
              ),
              AppTableColumn(
                id: 'copies',
                label: l10n.titleImportStatCopies,
                width: 96,
                alignment: Alignment.centerRight,
                cellBuilder: (_, draft) => cell('${draft.copies.length}'),
              ),
            ],
          ),
      ],
    );
  }
}
