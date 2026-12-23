// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';

/// Brings a library's existing book list in from a spreadsheet.
abstract interface class TitleImportRepository {
  /// Asks for an Excel or CSV file and reads it. Null when cancelled.
  ///
  /// Throws a `StorageException` when the file is not a spreadsheet this can
  /// read (`importFileUnreadable`), is an old or locked Excel file
  /// (`importFileOldExcel`), or has no rows (`importFileEmpty`).
  Future<ImportWorkbook?> pickWorkbook();

  /// What [importTitles] would write now, without writing it.
  Future<TitleImportPlan> previewImport(TitleImportRequest request);

  /// Writes every title and copy, or none of them.
  Future<TitleImportResult> importTitles(TitleImportRequest request);
}
