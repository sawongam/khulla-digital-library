// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/shared/presentation/catalog_labels.dart';
import 'package:khulla/features/catalog/title/domain/models/title_format.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/features/catalog/title_import/presentation/cubit/title_import_state.dart';
import 'package:khulla/features/catalog/title_import/presentation/title_import_labels.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// Which spreadsheet column fills each detail of a book.
class TitleImportColumnsSection extends StatelessWidget {
  const TitleImportColumnsSection({
    required this.state,
    required this.onChooseAnother,
    required this.onSheetChanged,
    required this.onColumnChanged,
    required this.onDefaultFormatChanged,
    super.key,
  });

  final TitleImportState state;
  final VoidCallback onChooseAnother;
  final ValueChanged<int> onSheetChanged;
  final void Function(TitleImportField field, int? column) onColumnChanged;
  final ValueChanged<String> onDefaultFormatChanged;

  /// The picker's "not in my file" choice. The dropdown reads null as
  /// nothing chosen yet, so it needs a value of its own.
  static const int _none = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sheets = state.workbook?.sheets ?? const <ImportSheet>[];
    final headings = state.headingRow?.cells ?? const <String>[];
    final width = (state.sheet?.rows ?? const <ImportRow>[])
        .map((row) => row.cells.length)
        .fold(0, (widest, length) => length > widest ? length : widest);
    final enabled = !state.isImporting;

    String columnLabel(int column) {
      if (column == _none) return l10n.titleImportNotInFile;
      final letter = _letterOf(column);
      final heading = state.headingRow?.cell(column) ?? '';
      return heading.isEmpty
          ? l10n.titleImportColumnUnnamed(letter)
          : l10n.titleImportColumnNamed(letter, heading);
    }

    final used = state.columns.values.toSet();
    final unused = [
      for (final (index, heading) in headings.indexed)
        if (heading.trim().isNotEmpty && !used.contains(index)) heading.trim(),
    ];

    final fields = [
      for (final field in TitleImportField.values)
        AppDropdownField<int>(
          label: field.label(l10n),
          required: field == TitleImportField.title,
          enabled: enabled,
          value: state.columns[field] ?? _none,
          items: [_none, for (var i = 0; i < width; i++) i],
          itemLabel: columnLabel,
          searchable: false,
          onChanged: (column) =>
              onColumnChanged(field, column == _none ? null : column),
        ),
    ];

    TitleFormat? defaultFormat;
    for (final format in state.formats) {
      if (format.id == state.defaultFormatId) defaultFormat = format;
    }

    return AppFormSection(
      title: l10n.titleImportColumnsHeading,
      description: l10n.titleImportColumnsBody,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            onPressed: enabled && !state.isReading ? onChooseAnother : null,
            child: Text(l10n.titleImportChooseAnother),
          ),
        ),
        if (sheets.length > 1)
          AppDropdownField<int>(
            label: l10n.titleImportSheet,
            enabled: enabled,
            value: state.sheetIndex,
            items: [for (var i = 0; i < sheets.length; i++) i],
            itemLabel: (index) => sheets[index].name,
            searchable: false,
            onChanged: (index) {
              if (index != null) onSheetChanged(index);
            },
          ),
        for (var i = 0; i < fields.length; i += 2)
          AppFormRow(children: fields.skip(i).take(2).toList()),
        AppDropdownField<TitleFormat>(
          label: l10n.titleImportDefaultFormat,
          enabled: enabled,
          value: defaultFormat,
          items: state.formats,
          itemLabel: (format) => format.label(l10n),
          searchable: false,
          onChanged: (format) {
            if (format != null) onDefaultFormatChanged(format.id);
          },
        ),
        if (unused.isNotEmpty)
          Text(
            l10n.titleImportUnusedColumns(unused.join(', ')),
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  /// The letter a spreadsheet shows over [column]: 0 is `A`, 26 is `AA`.
  static String _letterOf(int column) {
    var rest = column + 1;
    var letters = '';
    while (rest > 0) {
      rest--;
      letters = String.fromCharCode(0x41 + rest % 26) + letters;
      rest ~/= 26;
    }
    return letters;
  }
}
