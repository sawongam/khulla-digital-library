// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:xml/xml.dart';

/// Reads an `.xlsx`, CSV or tab-separated file into text cells.
///
/// The content decides what the file is, not its name: a renamed file is
/// common, and Android hands over some with no extension at all.
ImportWorkbook readSpreadsheet(Uint8List bytes, {required String fileName}) {
  if (_startsWith(bytes, const [0xD0, 0xCF, 0x11, 0xE0])) {
    // The container of `.xls` - and of an `.xlsx` saved with a password.
    throw const StorageException.because(AppErrorReason.importFileOldExcel);
  }

  final List<ImportSheet> sheets;
  try {
    sheets = _startsWith(bytes, const [0x50, 0x4B])
        ? _readXlsx(bytes)
        : [ImportSheet(name: '', rows: parseDelimited(_decodeText(bytes)))];
  } on AppException {
    rethrow;
  } on Object {
    // A truncated zip or broken XML fails in as many ways as there are
    // parsers; they all mean the same thing to the person holding the file.
    throw const StorageException.because(AppErrorReason.importFileUnreadable);
  }

  final filled = sheets.where((sheet) => sheet.rows.isNotEmpty).toList();
  if (filled.isEmpty) {
    throw const StorageException.because(AppErrorReason.importFileEmpty);
  }
  return ImportWorkbook(fileName: fileName, sheets: filled);
}

bool _startsWith(Uint8List bytes, List<int> signature) {
  if (bytes.length < signature.length) return false;
  for (final (index, byte) in signature.indexed) {
    if (bytes[index] != byte) return false;
  }
  return true;
}

// ── CSV ─────────────────────────────────────────────────────────────────────

/// Excel writes "Unicode text" as UTF-16 and plain CSV in the Windows code
/// page; everything else writes UTF-8.
String _decodeText(Uint8List bytes) {
  final utf16Little = _startsWith(bytes, const [0xFF, 0xFE]);
  if (utf16Little || _startsWith(bytes, const [0xFE, 0xFF])) {
    final data = ByteData.sublistView(bytes);
    final endian = utf16Little ? Endian.little : Endian.big;
    return String.fromCharCodes([
      for (var i = 2; i + 1 < bytes.length; i += 2) data.getUint16(i, endian),
    ]);
  }
  final body = _startsWith(bytes, const [0xEF, 0xBB, 0xBF])
      ? Uint8List.sublistView(bytes, 3)
      : bytes;
  // No text file holds a NUL; this is a picture or a PDF.
  if (body.contains(0)) {
    throw const StorageException.because(AppErrorReason.importFileUnreadable);
  }
  try {
    return utf8.decode(body);
  } on FormatException {
    return latin1.decode(body);
  }
}

/// Splits delimited text into rows, dropping the blank ones.
///
/// The delimiter is whichever of comma, semicolon and tab the text uses:
/// Excel writes semicolons where the comma is the decimal mark.
List<ImportRow> parseDelimited(String text) {
  final delimiter = _delimiterOf(text);
  final rows = <ImportRow>[];
  var cells = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  var number = 1;

  void endCell() {
    cells.add(_withoutFormulaGuard(cell.toString()));
    cell.clear();
  }

  void endRow() {
    endCell();
    if (cells.any((value) => value.trim().isNotEmpty)) {
      rows.add(ImportRow(number: number, cells: cells));
    }
    cells = [];
    number++;
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quoted) {
      if (char != '"') {
        cell.write(char);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (char == '"' && cell.isEmpty) {
      quoted = true;
    } else if (char == delimiter) {
      endCell();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      endRow();
    } else {
      cell.write(char);
    }
  }
  if (cell.isNotEmpty || cells.isNotEmpty) endRow();
  return rows;
}

String _delimiterOf(String text) {
  final counts = {',': 0, ';': 0, '\t': 0};
  var quoted = false;
  var lines = 0;
  for (var i = 0; i < text.length && lines < 20; i++) {
    final char = text[i];
    if (char == '"') quoted = !quoted;
    if (quoted) continue;
    if (char == '\n') lines++;
    if (counts[char] case final count?) counts[char] = count + 1;
  }
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

/// Undoes the quote our own CSV export puts before a value a spreadsheet
/// would run as a formula.
String _withoutFormulaGuard(String value) =>
    RegExp(r"^'[=+\-@\t\r]").hasMatch(value) ? value.substring(1) : value;

// ── XLSX ────────────────────────────────────────────────────────────────────

List<ImportSheet> _readXlsx(Uint8List bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);

  XmlDocument? part(String path) {
    final content = archive.findFile(path)?.readBytes();
    return content == null ? null : XmlDocument.parse(utf8.decode(content));
  }

  final workbook = part('xl/workbook.xml');
  if (workbook == null) {
    throw const StorageException.because(AppErrorReason.importFileUnreadable);
  }
  final targets = {
    for (final relation
        in part('xl/_rels/workbook.xml.rels')?.all('Relationship') ??
            const <XmlElement>[])
      relation.getAttribute('Id'): relation.getAttribute('Target') ?? '',
  };
  final strings = [
    for (final item
        in part('xl/sharedStrings.xml')?.all('si') ?? <XmlElement>[])
      _textOf(item),
  ];

  final sheets = <ImportSheet>[];
  for (final sheet in workbook.all('sheet')) {
    // A hidden sheet holds lookup lists, not something to offer as books.
    if ((sheet.getAttribute('state') ?? 'visible') != 'visible') continue;
    final id = sheet.attributes
        .where((attribute) => attribute.name.local == 'id')
        .firstOrNull
        ?.value;
    final target = targets[id];
    if (target == null) continue;
    final document = part(
      target.startsWith('/') ? target.substring(1) : 'xl/$target',
    );
    if (document == null) continue;
    sheets.add(
      ImportSheet(
        name: sheet.getAttribute('name') ?? '',
        rows: _sheetRows(document, strings),
      ),
    );
  }
  return sheets;
}

List<ImportRow> _sheetRows(XmlDocument sheet, List<String> strings) {
  final rows = <ImportRow>[];
  var number = 0;
  for (final row in sheet.all('row')) {
    // Both positions are optional in the format; without one, the row or
    // cell follows the previous.
    number = int.tryParse(row.getAttribute('r') ?? '') ?? number + 1;
    final cells = <String>[];
    var column = -1;
    for (final cell in row.findElements('c', namespaceUri: '*')) {
      column = _columnOf(cell.getAttribute('r')) ?? column + 1;
      final value = _cellText(cell, strings);
      if (value.trim().isEmpty) continue;
      while (cells.length < column) {
        cells.add('');
      }
      cells.add(value);
    }
    if (cells.isNotEmpty) rows.add(ImportRow(number: number, cells: cells));
  }
  return rows;
}

/// `C7` is column 2.
int? _columnOf(String? reference) {
  if (reference == null) return null;
  var column = 0;
  for (final unit in reference.codeUnits) {
    if (unit < 0x41 || unit > 0x5A) break;
    column = column * 26 + unit - 0x40;
  }
  return column == 0 ? null : column - 1;
}

String _cellText(XmlElement cell, List<String> strings) {
  final value =
      cell.findElements('v', namespaceUri: '*').firstOrNull?.innerText ?? '';
  return switch (cell.getAttribute('t')) {
    's' => strings[int.parse(value)],
    'inlineStr' => _textOf(cell),
    // `#N/A` and friends are not something the book is called.
    'e' => '',
    'str' || 'b' || 'd' => value,
    _ => _numberText(value),
  };
}

/// Numbers are stored as floating point, so an ISBN may arrive as
/// `9.7801403287210004E12` and a year as `1998.0`.
String _numberText(String value) {
  if (!value.contains(RegExp('[.eE]'))) return value;
  final number = double.tryParse(value);
  if (number == null) return value;
  final rounded = number.roundToDouble();
  // The noise is in the sixteenth digit; `45.5` is a real fraction.
  if ((number - rounded).abs() > rounded.abs() * 1e-14) return '$number';
  return rounded.toStringAsFixed(0);
}

/// Joins a string's formatting runs, leaving out phonetic guides.
String _textOf(XmlElement element) => element
    .all('t')
    .where((text) => text.parentElement?.name.local != 'rPh')
    .map((text) => text.innerText)
    .join();

extension on XmlNode {
  /// Descendants by local name: some programs prefix every tag.
  Iterable<XmlElement> all(String name) =>
      findAllElements(name, namespaceUri: '*');
}
