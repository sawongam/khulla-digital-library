// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:khulla/core/error/guard.dart';
import 'package:khulla/features/catalog/title_import/data/spreadsheet_reader.dart';
import 'package:khulla/features/catalog/title_import/data/title_import_local_data_source.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_repository.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';

/// [TitleImportRepository] over the system file picker and local catalogue.
///
/// A preview and the import itself run the same [planTitleImport], so what
/// the librarian was shown is what gets written.
@LazySingleton(as: TitleImportRepository)
class TitleImportRepositoryImpl implements TitleImportRepository {
  TitleImportRepositoryImpl(this._dataSource);

  final TitleImportLocalDataSource _dataSource;

  static const String _source = 'TitleImportRepositoryImpl';

  @override
  Future<ImportWorkbook?> pickWorkbook() => guardDatabase(
    () async {
      final picked = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Excel or CSV',
            // `.xls` cannot be read, but hiding it leaves the librarian
            // hunting for their file; choosing it says how to convert it.
            extensions: ['xlsx', 'xlsm', 'csv', 'tsv', 'txt', 'xls'],
            mimeTypes: [
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
              'application/vnd.ms-excel',
              'text/csv',
              'text/comma-separated-values',
              'text/tab-separated-values',
              'text/plain',
              // What Android calls a `.csv` it did not recognise.
              'application/octet-stream',
            ],
            uniformTypeIdentifiers: [
              'org.openxmlformats.spreadsheetml.sheet',
              'com.microsoft.excel.xls',
              'public.comma-separated-values-text',
              'public.tab-separated-values-text',
              'public.plain-text',
            ],
          ),
        ],
      );
      if (picked == null) return null;
      final bytes = await picked.readAsBytes();
      return await compute(_read, (bytes: bytes, fileName: picked.name));
    },
    source: '$_source.pickWorkbook',
  );

  @override
  Future<TitleImportPlan> previewImport(TitleImportRequest request) async =>
      planTitleImport(request, await _dataSource.findCatalogue());

  @override
  Future<TitleImportResult> importTitles(TitleImportRequest request) =>
      _dataSource.insertPlanned(
        (catalogue) => planTitleImport(request, catalogue),
      );
}

ImportWorkbook _read(({Uint8List bytes, String fileName}) file) =>
    readSpreadsheet(file.bytes, fileName: file.fileName);
