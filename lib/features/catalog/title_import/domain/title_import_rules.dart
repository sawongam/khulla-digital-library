// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/core/money/money.dart';
import 'package:khulla/features/catalog/title/domain/isbn.dart';
import 'package:khulla/features/catalog/title/domain/models/title_format.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_columns.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';

/// More copies than this in one cell is a mis-chosen column - an ISBN or a
/// price - not a purchase.
const int maxImportCopiesPerRow = 500;

/// Column limits of the catalogue tables, checked here so one long cell is
/// reported against its row instead of failing the whole import.
const int _maxTitle = 300;
const int _maxName = 200;
const int _maxEdition = 80;
const int _maxShelf = 60;
const int _maxIsbn = 20;

const String _defaultLanguage = 'English';

/// What the librarian chose: the sheet, its columns and the fallback format.
typedef TitleImportRequest = ({
  ImportSheet sheet,
  TitleImportColumns columns,
  List<TitleFormat> formats,
  String defaultFormatId,
});

/// What the catalogue already holds, as far as an import cares.
class TitleImportCatalogue {
  TitleImportCatalogue({required this.barcodes});

  /// Every barcode in use, archived copies included.
  final Set<String> barcodes;

  final Map<String, String> _titleIds = {};

  /// Records a live title so rows for the same work join it.
  void addTitle({
    required String id,
    required String title,
    required String author,
    String? isbn,
    String? edition,
    int? publishedYear,
  }) {
    final keys = _workKeys(
      title: title,
      author: author,
      isbn: isbn,
      edition: edition,
      publishedYear: publishedYear,
    );
    for (final key in keys) {
      _titleIds.putIfAbsent(key, () => id);
    }
  }
}

/// Decides what importing [request] into [catalogue] would write.
///
/// Rows describing the same work become one title: a register with a line per
/// physical book turns into titles with several copies. A work already in the
/// catalogue only gains copies whose barcodes are new, and without barcodes
/// its row is skipped - so importing the same file twice adds nothing.
TitleImportPlan planTitleImport(
  TitleImportRequest request,
  TitleImportCatalogue catalogue,
) {
  final issues = <TitleImportIssue>[];
  final drafts = <TitleImportDraft>[];
  final draftIndexes = <String, int>{};
  final fileBarcodes = <String>{};
  final formatIds = {
    for (final format in request.formats) ...{
      if (format.code case final code?) _fold(code): format.id,
      _fold(format.name): format.id,
    },
  };

  final headingRow = findImportHeadingRow(request.sheet);
  for (final row in request.sheet.rows.skip(headingRow + 1)) {
    String text(TitleImportField field) => row.cell(request.columns[field]);
    void note(TitleImportIssueKind kind, String value) => issues.add(
      TitleImportIssue(rowNumber: row.number, kind: kind, value: value),
    );
    void skip(TitleImportIssueKind kind, String value) => issues.add(
      TitleImportIssue(
        rowNumber: row.number,
        kind: kind,
        value: value,
        skipsRow: true,
      ),
    );
    String? limited(TitleImportField field, int max) {
      final value = text(field);
      if (value.isEmpty) return null;
      if (value.length <= max) return value;
      note(TitleImportIssueKind.valueTooLong, value);
      return null;
    }

    // A row with nothing in any column we were asked to read - a serial
    // number alone, a signature line - is not a book with a missing title.
    if (request.columns.values.every((column) => row.cell(column).isEmpty)) {
      continue;
    }
    final title = text(TitleImportField.title);
    if (title.isEmpty) {
      skip(TitleImportIssueKind.missingTitle, '');
      continue;
    }
    if (title.length > _maxTitle) {
      skip(TitleImportIssueKind.titleTooLong, title);
      continue;
    }

    final author = limited(TitleImportField.author, _maxName) ?? '';
    final edition = limited(TitleImportField.edition, _maxEdition);
    final shelf = limited(TitleImportField.shelf, _maxShelf);

    final isbnText = text(TitleImportField.isbn);
    final isbn = readImportIsbn(isbnText);
    if (isbn == null && isbnText.isNotEmpty) {
      note(TitleImportIssueKind.isbnUnreadable, isbnText);
    }

    final yearText = text(TitleImportField.publishedYear);
    final year = readImportYear(yearText);
    if (year == null && yearText.isNotEmpty) {
      note(TitleImportIssueKind.yearUnreadable, yearText);
    }

    // Copies are settled before the remaining details, so a row that turns
    // out to be skipped does not also complain about its price.
    final barcodes = <String>[];
    final listed = _splitBarcodes(text(TitleImportField.barcode));
    final clashes = <(TitleImportIssueKind, String)>[];
    for (final barcode in listed) {
      if (catalogue.barcodes.contains(barcode)) {
        clashes.add((TitleImportIssueKind.barcodeInUse, barcode));
      } else if (!fileBarcodes.add(barcode)) {
        clashes.add((TitleImportIssueKind.barcodeRepeated, barcode));
      } else {
        barcodes.add(barcode);
      }
    }

    final copiesText = text(TitleImportField.copies);
    final wanted = readImportCount(copiesText);
    final copiesReadable =
        copiesText.isEmpty ||
        (wanted != null && wanted <= maxImportCopiesPerRow);
    final copyCount = copiesReadable ? wanted ?? 1 : 1;
    final unnumbered = copyCount > listed.length
        ? copyCount - listed.length
        : 0;

    final keys = _workKeys(
      title: title,
      author: author,
      isbn: isbn,
      edition: edition,
      publishedYear: year,
    );
    final existingId = catalogue._titleIds[keys.first];

    if (clashes.isNotEmpty && barcodes.isEmpty) {
      final (kind, barcode) = clashes.first;
      skip(kind, barcode);
      continue;
    }
    if (existingId != null && barcodes.isEmpty) {
      skip(TitleImportIssueKind.alreadyInCatalogue, title);
      continue;
    }
    for (final (kind, barcode) in clashes) {
      note(kind, barcode);
    }
    if (!copiesReadable) {
      note(TitleImportIssueKind.copiesUnreadable, copiesText);
    }

    final copies = [
      for (final barcode in barcodes)
        TitleImportCopy(barcode: barcode, shelf: shelf),
      // On a catalogued work only new barcodes prove a new copy; an
      // unnumbered one may be a copy it already has.
      if (existingId == null)
        for (var i = 0; i < unnumbered; i++) TitleImportCopy(shelf: shelf),
    ];

    final known = draftIndexes[keys.first];
    if (known != null) {
      drafts[known] = drafts[known].withCopies(copies);
      continue;
    }

    final pagesText = text(TitleImportField.pages);
    final pages = readImportCount(pagesText);
    if ((pages == null || pages == 0) && pagesText.isNotEmpty) {
      note(TitleImportIssueKind.pagesUnreadable, pagesText);
    }

    final costText = text(TitleImportField.replacementCost);
    final cost = readImportCost(costText);
    if (cost == null && costText.isNotEmpty) {
      note(TitleImportIssueKind.costUnreadable, costText);
    }

    final formatText = text(TitleImportField.format);
    final formatId = formatIds[_fold(formatText)];
    if (formatId == null && formatText.isNotEmpty) {
      note(TitleImportIssueKind.formatUnknown, formatText);
    }

    final language = text(TitleImportField.language);
    final description = text(TitleImportField.description);
    final draft = TitleImportDraft(
      existingTitleId: existingId,
      title: title,
      author: author,
      formatId: formatId ?? request.defaultFormatId,
      language: language.isEmpty ? _defaultLanguage : language,
      replacementCost: cost ?? Money.zero,
      isbn: isbn,
      publisher: limited(TitleImportField.publisher, _maxName),
      publishedYear: year,
      edition: edition,
      pages: pages == 0 ? null : pages,
      description: description.isEmpty ? null : description,
      shelf: shelf,
      copies: copies,
    );
    for (final key in keys) {
      draftIndexes.putIfAbsent(key, () => drafts.length);
    }
    drafts.add(draft);
  }

  return TitleImportPlan(titles: drafts, issues: issues);
}

/// The ISBN in a cell, or null when there is none to trust.
///
/// Repairs what spreadsheets do to one: a leading zero dropped from an
/// ISBN-10, or a note after the number. A number already rounded to
/// `9.78014E+12` is refused, since its last digits are gone. Text that is not
/// a valid ISBN but could be a printed misprint is kept as typed, as the
/// title form does.
String? readImportIsbn(String text) {
  final value = _asciiDigits(text);
  final exact = normalizeIsbn(value);
  if (exact != null) return exact;
  if (RegExp(r'^\d{9}$').hasMatch(value)) {
    final restored = normalizeIsbn('0$value');
    if (restored != null) return restored;
  }
  for (final match in RegExp(r'\d[\d\s-]{8,}[\dXx]').allMatches(value)) {
    final found = normalizeIsbn(match.group(0)!);
    if (found != null) return found;
  }
  if (value.length > _maxIsbn) return null;
  final bare = value.replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^\d{8,13}[Xx]?$').hasMatch(bare) ? value : null;
}

/// The four-digit year in a cell - `1998`, `c1998`, `Oct 1998`, `२०५५`.
int? readImportYear(String text) {
  final match = RegExp(
    r'(?<!\d)\d{4}(?!\d)',
  ).firstMatch(_asciiDigits(text));
  if (match == null) return null;
  final year = int.parse(match.group(0)!);
  return year >= 1000 && year <= 2200 ? year : null;
}

/// The whole number a cell starts with - `320`, `1,024`, `320 p.`.
int? readImportCount(String text) {
  final match = RegExp(
    r'^(\d{1,3}(?:,\d{3})+|\d+)(?![\d.,])',
  ).firstMatch(_asciiDigits(text));
  if (match == null) return null;
  return int.tryParse(match.group(1)!.replaceAll(',', ''));
}

/// The amount in a cell. Only the number itself reaches [Money]: the dots in
/// `Rs. 450` and the dash in `450/-` are not part of it.
Money? readImportCost(String text) {
  final value = _asciiDigits(text);
  final match = RegExp(r'\d[\d,]*(?:\.\d+)?').firstMatch(value);
  if (match == null) return null;
  if (value.substring(0, match.start).trimRight().endsWith('-')) return null;
  return match.group(0)!.toMoney();
}

/// One cell may list the barcodes of several copies.
List<String> _splitBarcodes(String text) => [
  for (final part in text.split(RegExp(r'[,;\n]')))
    if (part.trim().isNotEmpty) part.trim(),
];

/// What identifies a work, strongest first.
///
/// With an ISBN that is the ISBN and the title; the title matters because a
/// set's volumes can share a number. Without one it is everything that sets
/// two editions apart. A work is found by its first key only, but can be
/// found under any of them, so a later row that omits the ISBN still joins it.
List<String> _workKeys({
  required String title,
  required String author,
  required String? isbn,
  required String? edition,
  required int? publishedYear,
}) {
  final bareIsbn = isbn == null ? null : normalizeIsbn(isbn);
  final details = [
    _fold(title),
    _fold(author),
    _fold(edition ?? ''),
    publishedYear ?? '',
  ];
  return [
    if (bareIsbn != null) 'isbn|$bareIsbn|${_fold(title)}',
    'text|${details.join('|')}',
  ];
}

String _fold(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Rewrites Devanagari digits, which a Nepali register may use throughout.
String _asciiDigits(String text) => text.trim().replaceAllMapped(
  RegExp('[०-९]'),
  (match) => '${match.group(0)!.codeUnitAt(0) - 0x0966}',
);
