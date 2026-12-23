// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/features/circulation/loan/data/loan_slip_printer.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan_slip.dart';
import 'package:khulla/features/settings/data/library_settings_repository_impl.dart';
import 'package:khulla/features/settings/data/local_library_settings_data_source.dart';
import 'package:pdf/pdf.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LoanSlipPrinter printer;

  setUp(() async {
    db = await openTestDatabase();
    printer = LoanSlipPrinter(
      LibrarySettingsRepositoryImpl(LocalLibrarySettingsDataSource(db)),
    );
  });

  tearDown(() => closeTestDatabase(db));

  LoanSlip slipOf(int books) => LoanSlip(
    heading: 'Books on loan',
    details: const ['Member: Sita Rai', 'Card: MEM-001'],
    books: [
      for (var i = 0; i < books; i++)
        (title: 'मुनामदन $i', detail: 'Due 6 Jan 2027 · KH-$i'),
    ],
    footer: const ['Please return by the due date.'],
  );

  Future<List<({double width, double height})>> pagesOf(
    WidgetTester tester,
    LoanSlip slip,
    PdfPageFormat format,
  ) async {
    final bytes = await tester.runAsync(
      () => printer.buildSlip(slip: slip, format: format),
    );
    return [
      for (final match in RegExp(
        r'/MediaBox\s*\[\s*0 0 ([\d.]+) ([\d.]+)\s*\]',
      ).allMatches(latin1.decode(bytes!)))
        (
          width: double.parse(match.group(1)!),
          height: double.parse(match.group(2)!),
        ),
    ];
  }

  testWidgets('a roll gets one page as long as the slip', (tester) async {
    final short = await pagesOf(tester, slipOf(1), PdfPageFormat.roll80);
    final long = await pagesOf(tester, slipOf(12), PdfPageFormat.roll80);

    expect(short, hasLength(1));
    expect(long, hasLength(1));
    expect(short.single.width, closeTo(PdfPageFormat.roll80.width, 0.1));
    expect(long.single.width, closeTo(PdfPageFormat.roll80.width, 0.1));
    expect(long.single.height, greaterThan(short.single.height));
  });

  testWidgets('a narrow roll keeps its own width', (tester) async {
    final pages = await pagesOf(tester, slipOf(2), PdfPageFormat.roll57);

    expect(pages.single.width, closeTo(PdfPageFormat.roll57.width, 0.1));
  });

  testWidgets('a long slip continues on the next sheet', (tester) async {
    final one = await pagesOf(tester, slipOf(2), PdfPageFormat.a4);
    final many = await pagesOf(tester, slipOf(60), PdfPageFormat.a4);

    expect(one, hasLength(1));
    expect(one.single.height, closeTo(PdfPageFormat.a4.height, 0.1));
    expect(many.length, greaterThan(1));
  });

  testWidgets('a slip longer than the driver page is split, not clipped', (
    tester,
  ) async {
    final pages = await pagesOf(
      tester,
      slipOf(40),
      const PdfPageFormat(80 * PdfPageFormat.mm, 200 * PdfPageFormat.mm),
    );

    expect(pages.length, greaterThan(1));
  });
}
