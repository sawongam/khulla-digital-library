// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title/data/local_title_data_source.dart';
import 'package:khulla/features/catalog/title/data/local_title_format_data_source.dart';
import 'package:khulla/features/catalog/title/domain/models/title_query.dart';
import 'package:khulla/features/catalog/title_import/data/local_title_import_data_source.dart';
import 'package:khulla/features/catalog/title_import/data/title_import_repository_impl.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_columns.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';

import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/test_database.dart';

/// The import against a real database: what lands, and what must not.
void main() {
  late AppDatabase db;
  late TitleImportRepositoryImpl repository;
  late String formatId;

  setUp(() async {
    db = await openTestDatabase();
    repository = TitleImportRepositoryImpl(LocalTitleImportDataSource(db));
    formatId = (await seedReferenceData(db)).formatId;
    // Onboarding writes this row, so the app never imports without it.
    await db
        .into(db.librarySettings)
        .insert(
          LibrarySettingsCompanion.insert(
            name: 'Test library',
            currency: 'NPR',
            currencyName: 'Rupee',
            currencySymbol: 'Rs',
            barcodePrefix: const Value('B'),
            barcodeNextValue: const Value(1),
            createdAt: DateTime(2026),
          ),
        );
  });

  tearDown(() => closeTestDatabase(db));

  Future<TitleImportRequest> request(
    List<List<String>> rows, {
    String? defaultFormatId,
  }) async {
    final sheet = ImportSheet(
      name: '',
      rows: [
        for (final (index, cells) in rows.indexed)
          ImportRow(number: index + 1, cells: cells),
      ],
    );
    return (
      sheet: sheet,
      columns: matchImportColumns(sheet.rows.first),
      formats: await LocalTitleFormatDataSource(db).findActiveFormats(),
      defaultFormatId: defaultFormatId ?? formatId,
    );
  }

  test('imports 2,000 books, finds them in search, and adds nothing the '
      'second time', () async {
    final list = await request([
      ['Title', 'Author', 'Copies', 'Shelf'],
      for (var i = 0; i < 2000; i++)
        ['Imported book $i', 'Author $i', '2', 'A'],
    ]);

    final result = await repository.importTitles(list);
    expect(result, (titleCount: 2000, copyCount: 4000));

    final found = await LocalTitleDataSource(
      db,
    ).findTitles(const TitleQuery(search: 'Imported book 1999'));
    expect(found.items.single.copyCount, 2);
    expect(found.items.single.shelf, 'A');

    final again = await repository.importTitles(list);
    expect(again, (titleCount: 0, copyCount: 0));
    expect((await db.select(db.copies).get()).length, 4000);
  });

  test('new numbers step over the file’s own and the catalogue’s', () async {
    await seedTitleWithCopy(db, formatId: formatId, barcode: 'B1');

    await repository.importTitles(
      await request([
        ['Title', 'Barcode'],
        ['Blank first', ''],
        ['Has one', 'B2'],
        ['Blank again', ''],
      ]),
    );

    final barcodes = (await db.select(db.copies).get()).map((c) => c.barcode);
    expect(barcodes.toSet(), {'B1', 'B2', 'B3', 'B4'});
    final settings = await db.select(db.librarySettings).getSingle();
    expect(settings.barcodeNextValue, 5);
  });

  test(
    'a barcode held by an archived copy is refused, not crashed on',
    () async {
      final seeded = await seedTitleWithCopy(db, formatId: formatId);
      await (db.update(db.copies)..where((c) => c.id.equals(seeded.copyId)))
          .write(CopiesCompanion(archivedAt: Value(DateTime(2026))));

      final plan = await repository.previewImport(
        await request([
          ['Title', 'Barcode'],
          ['Another', seeded.barcode],
        ]),
      );
      expect(plan.isEmpty, isTrue);
      expect(plan.skippedRowCount, 1);
    },
  );

  test('a failed write leaves nothing behind', () async {
    final list = await request([
      ['Title'],
      ['A'],
      ['B'],
    ], defaultFormatId: 'no-such-format');

    await expectLater(
      repository.importTitles(list),
      throwsA(isA<AppException>()),
    );
    expect(await db.select(db.titles).get(), isEmpty);
    expect(await db.select(db.copies).get(), isEmpty);
  });
}
