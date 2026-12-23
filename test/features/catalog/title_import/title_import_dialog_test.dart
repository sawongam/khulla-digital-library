// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/features/catalog/title/domain/models/title_format.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_repository.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';
import 'package:khulla/features/catalog/title_import/presentation/cubit/title_import_cubit.dart';
import 'package:khulla/features/catalog/title_import/presentation/title_import_dialog.dart';
import 'package:khulla/l10n/gen/app_localizations.dart';
import 'package:khulla/shared/domain/reference_data_repository.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// Plans for real; only the file picker and the write are faked.
class _FakeImports implements TitleImportRepository {
  TitleImportRequest? imported;

  @override
  Future<ImportWorkbook?> pickWorkbook() async => ImportWorkbook(
    fileName: 'our-books.xlsx',
    sheets: [
      const ImportSheet(
        name: 'Cover',
        rows: [
          ImportRow(number: 1, cells: ['Shree Community Library']),
        ],
      ),
      ImportSheet(
        name: 'Books',
        rows: [
          const ImportRow(
            number: 1,
            cells: ['Title', 'Author', 'Year', 'Subject', 'Long remarks '],
          ),
          for (var i = 2; i < 40; i++)
            ImportRow(
              number: i,
              cells: ['A rather long book title number $i', 'Author', 'n.d.'],
            ),
        ],
      ),
    ],
  );

  @override
  Future<TitleImportPlan> previewImport(TitleImportRequest request) async =>
      planTitleImport(request, TitleImportCatalogue(barcodes: {}));

  @override
  Future<TitleImportResult> importTitles(TitleImportRequest request) async {
    imported = request;
    return (titleCount: 38, copyCount: 38);
  }
}

class _FakeReferenceData extends Fake implements ReferenceDataRepository {
  @override
  Future<List<TitleFormat>> findActiveFormats() async => [
    TitleFormat(
      id: 'book',
      code: 'book',
      name: 'Book',
      sortOrder: 0,
      isSystem: true,
      createdAt: DateTime(2026),
    ),
  ];
}

Future<TitleImportCubit> _pump(
  WidgetTester tester,
  Size size,
  _FakeImports imports, {
  String locale = 'en',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = TitleImportCubit(imports, _FakeReferenceData());
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: Locale(locale),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: const TitleImportDialog(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  // The test font draws every character a full em wide, which overflows
  // footers that fit in the app's own.
  setUpAll(() async {
    final poppins = FontLoader('packages/khulla_ui/Poppins');
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      poppins.addFont(
        rootBundle.load(
          'packages/khulla_ui/assets/fonts/Poppins/Poppins-$weight.ttf',
        ),
      );
    }
    await poppins.load();
  });

  for (final (name, size) in const [
    ('phone', Size(360, 740)),
    ('desktop', Size(1440, 900)),
  ]) {
    for (final locale in ['en', 'ne']) {
      testWidgets('both steps lay out on a $name in $locale', (tester) async {
        final cubit = await _pump(
          tester,
          size,
          _FakeImports(),
          locale: locale,
        );
        expect(tester.takeException(), isNull);

        await cubit.pickWorkbook();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('our-books.xlsx'), findsOneWidget);
      });
    }
  }

  testWidgets('chooses the sheet with books, and imports what it previewed', (
    tester,
  ) async {
    final imports = _FakeImports();
    final cubit = await _pump(tester, const Size(1440, 900), imports);
    await tester.tap(find.text('Choose a file'));
    await tester.pumpAndSettle();

    expect(cubit.state.sheet!.name, 'Books');
    expect(find.text('Not imported: Subject, Long remarks'), findsOneWidget);
    expect(find.text('And 30 more.'), findsOneWidget);
    expect(find.text('Import 38 titles'), findsOneWidget);

    await cubit.importTitles();
    expect(imports.imported!.columns, {
      TitleImportField.title: 0,
      TitleImportField.author: 1,
      TitleImportField.publishedYear: 2,
    });
  });

  test('a column moves to the field it is given to, and losing the title '
      'column stops the import', () async {
    final cubit = TitleImportCubit(_FakeImports(), _FakeReferenceData());
    await cubit.pickWorkbook();
    expect(cubit.state.canImport, isTrue);

    await cubit.columnChanged(TitleImportField.description, 0);
    expect(cubit.state.columns.containsKey(TitleImportField.title), isFalse);
    expect(cubit.state.plan, isNull);
    expect(cubit.state.canImport, isFalse);
    await cubit.close();
  });
}
