// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:equatable/equatable.dart';

/// A spreadsheet file the librarian picked, read into plain text cells.
class ImportWorkbook extends Equatable {
  const ImportWorkbook({required this.fileName, required this.sheets});

  final String fileName;

  /// Only sheets that hold something; never empty.
  final List<ImportSheet> sheets;

  @override
  List<Object?> get props => [fileName, sheets];
}

/// One sheet. A CSV file is a workbook with a single unnamed one.
class ImportSheet extends Equatable {
  const ImportSheet({required this.name, required this.rows});

  final String name;

  /// The rows holding at least one value, in order.
  final List<ImportRow> rows;

  @override
  List<Object?> get props => [name, rows];
}

/// One row, carrying the number the spreadsheet program shows beside it so a
/// problem can be reported where the librarian will look for it.
class ImportRow extends Equatable {
  const ImportRow({required this.number, required this.cells});

  final int number;
  final List<String> cells;

  /// The trimmed text at [column], blank when unmapped or past the row's end.
  String cell(int? column) =>
      column == null || column >= cells.length ? '' : cells[column].trim();

  @override
  List<Object?> get props => [number, cells];
}
