// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';

/// Which column of the sheet feeds each field. A field that is not a key is
/// not in the file.
typedef TitleImportColumns = Map<TitleImportField, int>;

/// How far down a heading row may sit. Registers often open with the
/// library's name and a date before the headings.
const int _headingSearchDepth = 15;

/// Reduces a heading to what identifies it: `Accession No. ` and
/// `accession_no` are the same column, and so are `Price` and `Price (Rs)`.
String normalizeImportHeading(String heading) => heading
    .replaceAll(RegExp(r'\([^)]*\)|\[[^\]]*\]'), '')
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]', unicode: true), '');

/// Finds which column each field is in from the headings in [row].
///
/// The first matching column wins, so a second *Price* column is left for the
/// librarian to choose rather than silently replacing the first.
TitleImportColumns matchImportColumns(ImportRow row) {
  final columns = <TitleImportField, int>{};
  for (final (index, cell) in row.cells.indexed) {
    final heading = normalizeImportHeading(cell);
    if (heading.isEmpty) continue;
    for (final field in TitleImportField.values) {
      if (field.aliases.contains(heading)) {
        columns.putIfAbsent(field, () => index);
        break;
      }
    }
  }
  return columns;
}

/// Index into [ImportSheet.rows] of the row that names the columns: the one
/// near the top with the most headings we recognise, else the first row.
int findImportHeadingRow(ImportSheet sheet) {
  var best = 0;
  var bestMatches = 0;
  for (final (index, row) in sheet.rows.take(_headingSearchDepth).indexed) {
    final matches = matchImportColumns(row).length;
    if (matches > bestMatches) {
      best = index;
      bestMatches = matches;
    }
  }
  return best;
}
