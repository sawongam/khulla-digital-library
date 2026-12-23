// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title_import/data/spreadsheet_reader.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';

ImportWorkbook _read(List<int> bytes) =>
    readSpreadsheet(Uint8List.fromList(bytes), fileName: 'books');

List<List<String>> _cells(ImportWorkbook workbook) => [
  for (final row in workbook.sheets.first.rows) row.cells,
];

Matcher _fails(AppErrorReason reason) => throwsA(
  isA<StorageException>().having((error) => error.reason, 'reason', reason),
);

List<int> _xlsx(String sheetData) {
  final archive = Archive();
  void add(String path, String xml) =>
      archive.addFile(ArchiveFile.bytes(path, utf8.encode(xml)));
  add(
    'xl/workbook.xml',
    '''
<workbook xmlns:r="rels"><sheets>
<sheet name="Lists" state="hidden" r:id="rId2"/>
<sheet name="Books" r:id="rId1"/>
</sheets></workbook>''',
  );
  add(
    'xl/_rels/workbook.xml.rels',
    '''
<Relationships>
<Relationship Id="rId1" Target="worksheets/sheet1.xml"/>
<Relationship Id="rId2" Target="/xl/worksheets/sheet1.xml"/>
</Relationships>''',
  );
  add(
    'xl/sharedStrings.xml',
    '''
<sst><si><t>Title</t></si>
<si><r><t>Muna </t></r><r><t>Madan</t></r><rPh><t>x</t></rPh></si>
</sst>''',
  );
  add(
    'xl/worksheets/sheet1.xml',
    '<worksheet><sheetData>$sheetData</sheetData></worksheet>',
  );
  return ZipEncoder().encode(archive);
}

void main() {
  group('CSV', () {
    test('reads quotes, line breaks in cells and numbers rows', () {
      final workbook = _read(
        utf8.encode('Title,Author\r\n"A, ""B""\nC",X\r\n\r\nD,Y'),
      );
      expect(_cells(workbook), [
        ['Title', 'Author'],
        ['A, "B"\nC', 'X'],
        ['D', 'Y'],
      ]);
      expect(workbook.sheets.single.rows.map((r) => r.number), [1, 2, 4]);
    });

    test('detects semicolons and tabs', () {
      expect(_cells(_read(utf8.encode('a;b,c\n1;2'))).first, ['a', 'b,c']);
      expect(_cells(_read(utf8.encode('a\tb\n1\t2'))).first, ['a', 'b']);
    });

    test('decodes UTF-8 with a mark, UTF-16 and the Windows code page', () {
      expect(_cells(_read([0xEF, 0xBB, 0xBF, ...utf8.encode('मुना')])), [
        ['मुना'],
      ]);
      final utf16 = [
        0xFF,
        0xFE,
        for (final unit in 'मुना\tb'.codeUnits) ...[unit & 0xFF, unit >> 8],
      ];
      expect(_cells(_read(utf16)), [
        ['मुना', 'b'],
      ]);
      expect(_cells(_read(latin1.encode('Café'))), [
        ['Café'],
      ]);
    });

    test('undoes the formula guard our own export adds', () {
      expect(_cells(_read(utf8.encode("'+977,'tis"))), [
        ['+977', "'tis"],
      ]);
    });
  });

  test('XLSX: shared strings, gaps, float noise and hidden sheets', () {
    final workbook = _read(
      _xlsx('''
<row r="1"><c r="A1" t="s"><v>0</v></c></row>
<row r="4"><c r="A4" t="s"><v>1</v></c>
<c r="C4"><v>9.7801403287210004E12</v></c>
<c r="D4"><v>1998.0</v></c><c r="E4"><v>45.5</v></c>
<c r="F4" t="e"><v>#N/A</v></c>
<c r="AA4" t="inlineStr"><is><t>far</t></is></c></row>'''),
    );
    expect(workbook.sheets.single.name, 'Books');
    final row = workbook.sheets.single.rows.last;
    expect(row.number, 4);
    expect(row.cells.take(5), [
      'Muna Madan',
      '',
      '9780140328721',
      '1998',
      '45.5',
    ]);
    expect(row.cell(5), '');
    expect(row.cell(26), 'far');
  });

  test('refuses what it cannot read, saying why', () {
    expect(
      () => _read([0xD0, 0xCF, 0x11, 0xE0, 0xA1]),
      _fails(AppErrorReason.importFileOldExcel),
    );
    expect(
      () => _read([0x50, 0x4B, 3, 4, 9, 9]),
      _fails(AppErrorReason.importFileUnreadable),
    );
    expect(
      () => _read([0x25, 0x50, 0x44, 0x46, 0]),
      _fails(AppErrorReason.importFileUnreadable),
    );
    expect(() => _read([]), _fails(AppErrorReason.importFileEmpty));
    expect(() => _read(_xlsx('')), _fails(AppErrorReason.importFileEmpty));
  });
}
