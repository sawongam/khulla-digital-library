// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:equatable/equatable.dart';
import 'package:khulla/core/money/money.dart';

/// What an import will write, and every row it had something to say about.
class TitleImportPlan extends Equatable {
  const TitleImportPlan({required this.titles, required this.issues});

  final List<TitleImportDraft> titles;

  /// In row order.
  final List<TitleImportIssue> issues;

  int get newTitleCount =>
      titles.where((title) => title.existingTitleId == null).length;

  int get copyCount =>
      titles.fold(0, (total, title) => total + title.copies.length);

  int get skippedRowCount => {
    for (final issue in issues)
      if (issue.skipsRow) issue.rowNumber,
  }.length;

  bool get isEmpty => titles.isEmpty;

  @override
  List<Object?> get props => [titles, issues];
}

/// One work with the copies to add to it.
class TitleImportDraft extends Equatable {
  const TitleImportDraft({
    required this.title,
    required this.author,
    required this.formatId,
    required this.language,
    required this.replacementCost,
    required this.copies,
    this.existingTitleId,
    this.isbn,
    this.publisher,
    this.publishedYear,
    this.edition,
    this.pages,
    this.description,
    this.shelf,
  });

  /// Set when the work is already catalogued, so only [copies] are written.
  final String? existingTitleId;

  final String title;

  /// Blank when the list has no author; old registers often do not.
  final String author;
  final String formatId;
  final String language;
  final Money replacementCost;
  final String? isbn;
  final String? publisher;
  final int? publishedYear;
  final String? edition;
  final int? pages;
  final String? description;
  final String? shelf;
  final List<TitleImportCopy> copies;

  TitleImportDraft withCopies(List<TitleImportCopy> more) => TitleImportDraft(
    existingTitleId: existingTitleId,
    title: title,
    author: author,
    formatId: formatId,
    language: language,
    replacementCost: replacementCost,
    isbn: isbn,
    publisher: publisher,
    publishedYear: publishedYear,
    edition: edition,
    pages: pages,
    description: description,
    shelf: shelf,
    copies: [...copies, ...more],
  );

  @override
  List<Object?> get props => [
    existingTitleId,
    title,
    author,
    formatId,
    language,
    replacementCost,
    isbn,
    publisher,
    publishedYear,
    edition,
    pages,
    description,
    shelf,
    copies,
  ];
}

/// One physical copy to add. A null [barcode] takes the library's next number.
class TitleImportCopy extends Equatable {
  const TitleImportCopy({this.barcode, this.shelf});

  final String? barcode;
  final String? shelf;

  @override
  List<Object?> get props => [barcode, shelf];
}

/// Why a row was left out, or which of its values was.
enum TitleImportIssueKind {
  missingTitle,
  titleTooLong,
  alreadyInCatalogue,
  barcodeInUse,
  barcodeRepeated,
  valueTooLong,
  isbnUnreadable,
  yearUnreadable,
  pagesUnreadable,
  costUnreadable,
  copiesUnreadable,
  formatUnknown,
}

/// One thing to tell the librarian about one row.
class TitleImportIssue extends Equatable {
  const TitleImportIssue({
    required this.rowNumber,
    required this.kind,
    this.value = '',
    this.skipsRow = false,
  });

  final int rowNumber;
  final TitleImportIssueKind kind;

  /// The text that caused it, as it stands in the file.
  final String value;

  /// Whether nothing of the row is imported. Otherwise only [value] is lost.
  final bool skipsRow;

  @override
  List<Object?> get props => [rowNumber, kind, value, skipsRow];
}

/// What an import wrote.
typedef TitleImportResult = ({int titleCount, int copyCount});
