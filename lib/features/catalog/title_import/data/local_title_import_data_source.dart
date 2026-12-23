// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/core/error/guard.dart';
import 'package:khulla/features/catalog/copy/data/mappers/copy_row_mappers.dart';
import 'package:khulla/features/catalog/copy/domain/models/copy.dart';
import 'package:khulla/features/catalog/shared/domain/copy_status.dart';
import 'package:khulla/features/catalog/title/data/mappers/title_row_mappers.dart';
import 'package:khulla/features/catalog/title/domain/models/title.dart';
import 'package:khulla/features/catalog/title_import/data/title_import_local_data_source.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';
import 'package:khulla/features/settings/data/tables/library_settings.dart';
import 'package:uuid/uuid.dart';

/// Drift-backed [TitleImportLocalDataSource].
///
/// Barcodes are allocated in memory and rows written in batches: adding
/// copies one at a time costs several queries each, which a list of a few
/// thousand books turns into minutes.
@LazySingleton(as: TitleImportLocalDataSource)
class LocalTitleImportDataSource implements TitleImportLocalDataSource {
  LocalTitleImportDataSource(this._db);

  final AppDatabase _db;

  static const String _source = 'LocalTitleImportDataSource';
  static const Uuid _uuid = Uuid();

  @override
  Future<TitleImportCatalogue> findCatalogue() =>
      guardDatabase(_readCatalogue, source: '$_source.findCatalogue');

  Future<TitleImportCatalogue> _readCatalogue() async {
    // Archived copies count: the unique index does not care that they are
    // out of sight.
    final barcode = _db.copies.barcode;
    final barcodes = await (_db.selectOnly(
      _db.copies,
    )..addColumns([barcode])).map((row) => row.read(barcode)!).get();
    final titles = await (_db.select(
      _db.titles,
    )..where((title) => title.archivedAt.isNull())).get();

    final catalogue = TitleImportCatalogue(barcodes: barcodes.toSet());
    for (final title in titles) {
      catalogue.addTitle(
        id: title.id,
        title: title.title,
        author: title.author,
        isbn: title.isbn,
        edition: title.edition,
        publishedYear: title.publishedYear,
      );
    }
    return catalogue;
  }

  @override
  Future<TitleImportResult> insertPlanned(
    TitleImportPlan Function(TitleImportCatalogue catalogue) plan,
  ) => guardDatabase(
    () => _db.transaction(() async {
      final catalogue = await _readCatalogue();
      final planned = plan(catalogue);
      if (planned.isEmpty) return (titleCount: 0, copyCount: 0);

      final now = DateTime.now();
      final settings =
          await (_db.select(_db.librarySettings)..where(
                (s) => s.id.equals(LibrarySettings.singletonId),
              ))
              .getSingle();
      // The file's own numbers are taken first, so the sequence steps over
      // them wherever in the file they come.
      final taken = {
        ...catalogue.barcodes,
        for (final draft in planned.titles)
          for (final copy in draft.copies) ?copy.barcode,
      };
      var next = settings.barcodeNextValue;
      String nextBarcode() {
        while (!taken.add('${settings.barcodePrefix}$next')) {
          next++;
        }
        return '${settings.barcodePrefix}${next++}';
      }

      final titles = <TitlesCompanion>[];
      final copies = <CopiesCompanion>[];
      for (final draft in planned.titles) {
        final titleId = draft.existingTitleId ?? _uuid.v4();
        if (draft.existingTitleId == null) {
          titles.add(_titleOf(draft, titleId, now).toCompanion());
        }
        for (final copy in draft.copies) {
          copies.add(
            Copy(
              id: _uuid.v4(),
              barcode: copy.barcode ?? nextBarcode(),
              titleId: titleId,
              titleName: draft.title,
              shelf: copy.shelf ?? draft.shelf ?? '',
              status: CopyStatus.available,
              acquiredAt: now,
            ).toCompanion(createdAt: now, updatedAt: now),
          );
        }
      }

      await _db.batch((batch) {
        batch
          ..insertAll(_db.titles, titles)
          ..insertAll(_db.copies, copies);
      });
      if (next != settings.barcodeNextValue) {
        await (_db.update(_db.librarySettings)..where(
              (s) => s.id.equals(LibrarySettings.singletonId),
            ))
            .write(
              LibrarySettingsCompanion(
                barcodeNextValue: Value(next),
                updatedAt: Value(now),
              ),
            );
      }
      return (titleCount: titles.length, copyCount: copies.length);
    }),
    source: '$_source.insertPlanned',
  );

  Title _titleOf(TitleImportDraft draft, String id, DateTime now) => Title(
    id: id,
    title: draft.title,
    author: draft.author,
    formatId: draft.formatId,
    formatName: '',
    isbn: draft.isbn,
    publisher: draft.publisher,
    publishedYear: draft.publishedYear,
    edition: draft.edition,
    language: draft.language,
    pages: draft.pages,
    description: draft.description,
    shelf: draft.shelf,
    lendable: true,
    replacementCost: draft.replacementCost,
    createdAt: now,
    updatedAt: now,
    copyCount: 0,
    availableCount: 0,
  );
}
