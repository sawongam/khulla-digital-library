// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/money/money.dart';
import 'package:khulla/features/catalog/title/domain/models/title_format.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_columns.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';
import 'package:khulla/features/catalog/title_import/presentation/title_import_labels.dart';
import 'package:khulla/l10n/gen/app_localizations_en.dart';
import 'package:khulla/l10n/gen/app_localizations_ne.dart';

ImportSheet _sheet(List<List<String>> rows) => ImportSheet(
  name: '',
  rows: [
    for (final (index, cells) in rows.indexed)
      ImportRow(number: index + 1, cells: cells),
  ],
);

final List<TitleFormat> _formats = [
  for (final (id, name) in [('f-book', 'Book'), ('f-map', 'Map')])
    TitleFormat(
      id: id,
      name: name,
      sortOrder: 0,
      isSystem: false,
      createdAt: DateTime(2026),
    ),
];

TitleImportPlan _plan(
  List<List<String>> rows, {
  TitleImportCatalogue? catalogue,
}) {
  final sheet = _sheet(rows);
  return planTitleImport(
    (
      sheet: sheet,
      columns: matchImportColumns(sheet.rows[findImportHeadingRow(sheet)]),
      formats: _formats,
      defaultFormatId: 'f-book',
    ),
    catalogue ?? TitleImportCatalogue(barcodes: {}),
  );
}

List<(int, TitleImportIssueKind, bool)> _issues(TitleImportPlan plan) => [
  for (final issue in plan.issues)
    (issue.rowNumber, issue.kind, issue.skipsRow),
];

void main() {
  group('columns', () {
    test('matches the headings registers use', () {
      final columns = matchImportColumns(
        const ImportRow(
          number: 1,
          cells: [
            'S.N.',
            'Accession No.',
            'Name of the Book',
            "Author's Name",
            'Price (Rs.)',
            'No. of Copies',
            'Subject',
            'call_no',
          ],
        ),
      );
      expect(columns, {
        TitleImportField.barcode: 1,
        TitleImportField.title: 2,
        TitleImportField.author: 3,
        TitleImportField.replacementCost: 4,
        TitleImportField.copies: 5,
        TitleImportField.shelf: 7,
      });
    });

    test('every template heading maps back to its own field', () {
      for (final l10n in [AppLocalizationsEn(), AppLocalizationsNe()]) {
        final columns = matchImportColumns(
          ImportRow(
            number: 1,
            cells: [
              for (final field in TitleImportField.values) field.label(l10n),
            ],
          ),
        );
        expect(columns, {
          for (final field in TitleImportField.values) field: field.index,
        }, reason: l10n.localeName);
      }
    });

    test('no alias belongs to two fields, and all are normalized', () {
      final seen = <String>{};
      for (final field in TitleImportField.values) {
        for (final alias in field.aliases) {
          expect(seen.add(alias), isTrue, reason: alias);
          expect(normalizeImportHeading(alias), alias);
        }
      }
    });

    test('finds headings below a banner', () {
      final sheet = _sheet([
        ['Shree School Library'],
        ['Book list 2082'],
        ['Title', 'Author'],
        ['Muna Madan', 'Devkota'],
      ]);
      expect(findImportHeadingRow(sheet), 2);
      expect(_plan([for (final r in sheet.rows) r.cells]).titles.length, 1);
    });
  });

  group('rows', () {
    test('a register line per copy becomes one title with its copies', () {
      final plan = _plan([
        ['Title', 'Author', 'Accession No', 'Shelf'],
        ['Muna Madan', 'Devkota', '101', 'A1'],
        ['muna  madan', 'devkota ', '102', 'B2'],
        ['Seto Dharti', 'Neupane', '103', ''],
      ]);
      expect(plan.titles.length, 2);
      expect(plan.titles.first.copies, const [
        TitleImportCopy(barcode: '101', shelf: 'A1'),
        TitleImportCopy(barcode: '102', shelf: 'B2'),
      ]);
      expect(plan.issues, isEmpty);
    });

    test('editions of one work stay apart', () {
      final plan = _plan([
        ['Title', 'Author', 'Edition', 'ISBN'],
        ['Physics', 'Resnick', '1st', ''],
        ['Physics', 'Resnick', '2nd', ''],
        ['Atlas', '', '', '9780140328721'],
        ['Atlas', '', '', '0140328726'],
      ]);
      expect(plan.titles.length, 4);
    });

    test('a copies column sets the count, and blank means one', () {
      final plan = _plan([
        ['Title', 'Copies', 'Barcode'],
        ['A', '3', ''],
        ['B', '', ''],
        ['C', '0', ''],
        ['D', '3', '7, 8'],
        ['E', '9780140328721', ''],
      ]);
      expect(
        [for (final title in plan.titles) title.copies.length],
        [3, 1, 0, 3, 1],
      );
      expect(plan.titles[3].copies.map((c) => c.barcode), ['7', '8', null]);
      expect(_issues(plan), [
        (6, TitleImportIssueKind.copiesUnreadable, false),
      ]);
    });

    test('rows without a title are reported, serial numbers alone are not', () {
      final plan = _plan([
        ['SN', 'Title', 'Author'],
        ['1', 'A', ''],
        ['2', '', 'Someone'],
        ['3', '', ''],
      ]);
      expect(plan.titles.length, 1);
      expect(_issues(plan), [(3, TitleImportIssueKind.missingTitle, true)]);
    });

    test('unreadable details are left blank and reported', () {
      final plan = _plan([
        ['Title', 'ISBN', 'Year', 'Pages', 'Price', 'Format', 'Publisher'],
        ['A', '9.78014E+12', 'n.d.', 'many', 'gift', 'Scroll', 'x' * 201],
      ]);
      final title = plan.titles.single;
      expect(title.isbn, isNull);
      expect(title.publishedYear, isNull);
      expect(title.pages, isNull);
      expect(title.publisher, isNull);
      expect(title.replacementCost, Money.zero);
      expect(title.formatId, 'f-book');
      expect(plan.issues.map((issue) => issue.kind).toSet(), {
        TitleImportIssueKind.isbnUnreadable,
        TitleImportIssueKind.yearUnreadable,
        TitleImportIssueKind.pagesUnreadable,
        TitleImportIssueKind.costUnreadable,
        TitleImportIssueKind.formatUnknown,
        TitleImportIssueKind.valueTooLong,
      });
      expect(plan.skippedRowCount, 0);
    });

    test('formats match by name whatever the case', () {
      final plan = _plan([
        ['Title', 'Type'],
        ['A', 'MAP'],
      ]);
      expect(plan.titles.single.formatId, 'f-map');
    });
  });

  group('against the catalogue', () {
    TitleImportCatalogue catalogue() =>
        TitleImportCatalogue(barcodes: {'101'})..addTitle(
          id: 't1',
          title: 'Muna Madan',
          author: 'Devkota',
          isbn: '978-0-14-032872-1',
        );

    test('a catalogued work without new barcodes is skipped', () {
      final plan = _plan([
        ['Title', 'Author', 'ISBN'],
        ['Muna Madan', 'L. P. Devkota', '9780140328721'],
        ['Muna Madan', 'Devkota', ''],
      ], catalogue: catalogue());
      expect(plan.titles, isEmpty);
      expect(plan.skippedRowCount, 2);
    });

    test('a new barcode joins the catalogued work', () {
      final plan = _plan([
        ['Title', 'Author', 'Barcode'],
        ['Muna Madan', 'Devkota', '101'],
        ['Muna Madan', 'Devkota', '102'],
        ['Muna Madan', 'Devkota', '102'],
      ], catalogue: catalogue());
      expect(plan.titles.single.existingTitleId, 't1');
      expect(plan.titles.single.copies.single.barcode, '102');
      expect(plan.newTitleCount, 0);
      expect(_issues(plan), [
        (2, TitleImportIssueKind.barcodeInUse, true),
        (4, TitleImportIssueKind.barcodeRepeated, true),
      ]);
    });
  });

  test('reads values the way registers write them', () {
    expect(readImportIsbn('978-0-14-032872-1'), '9780140328721');
    expect(readImportIsbn('140328726'), '0140328726');
    expect(readImportIsbn('9780140328721 (paperback)'), '9780140328721');
    expect(readImportIsbn('9780140328722'), '9780140328722');
    expect(readImportIsbn('N/A'), isNull);

    expect(readImportYear('c1998'), 1998);
    expect(readImportYear('२०५५'), 2055);
    expect(readImportYear('12/03/1998'), 1998);
    expect(readImportYear('19981'), isNull);

    expect(readImportCount('1,024'), 1024);
    expect(readImportCount('320 p.'), 320);
    expect(readImportCount('12.5'), isNull);

    expect(readImportCost('Rs. 450'), Money.major(450));
    expect(readImportCost('450/-'), Money.major(450));
    expect(readImportCost('NPR 1,240.50'), Money.major(1240.5));
    expect(readImportCost('रु ४५०'), Money.major(450));
    expect(readImportCost('-5'), isNull);
  });
}
