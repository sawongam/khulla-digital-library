// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/l10n/l10n.dart';

/// What each importable detail is called, on the form and in the template.
extension TitleImportFieldX on TitleImportField {
  String label(AppLocalizations l10n) => switch (this) {
    TitleImportField.title => l10n.titleImportFieldTitle,
    TitleImportField.author => l10n.titleImportFieldAuthor,
    TitleImportField.isbn => l10n.titleImportFieldIsbn,
    TitleImportField.copies => l10n.titleImportFieldCopies,
    TitleImportField.barcode => l10n.titleImportFieldBarcode,
    TitleImportField.shelf => l10n.titleImportFieldShelf,
    TitleImportField.publisher => l10n.titleImportFieldPublisher,
    TitleImportField.publishedYear => l10n.titleImportFieldYear,
    TitleImportField.edition => l10n.titleImportFieldEdition,
    TitleImportField.language => l10n.titleImportFieldLanguage,
    TitleImportField.pages => l10n.titleImportFieldPages,
    TitleImportField.format => l10n.titleImportFieldFormat,
    TitleImportField.replacementCost => l10n.titleImportFieldCost,
    TitleImportField.description => l10n.titleImportFieldDescription,
  };
}

/// The sentence for one thing the import could not take from a row.
extension TitleImportIssueX on TitleImportIssue {
  String label(AppLocalizations l10n) => switch (kind) {
    TitleImportIssueKind.missingTitle => l10n.titleImportIssueMissingTitle,
    TitleImportIssueKind.titleTooLong => l10n.titleImportIssueTitleTooLong,
    TitleImportIssueKind.alreadyInCatalogue =>
      l10n.titleImportIssueAlreadyInCatalogue(value),
    TitleImportIssueKind.barcodeInUse => l10n.titleImportIssueBarcodeInUse(
      value,
    ),
    TitleImportIssueKind.barcodeRepeated =>
      l10n.titleImportIssueBarcodeRepeated(value),
    TitleImportIssueKind.valueTooLong => l10n.titleImportIssueValueTooLong(
      value,
    ),
    TitleImportIssueKind.isbnUnreadable => l10n.titleImportIssueIsbn(value),
    TitleImportIssueKind.yearUnreadable => l10n.titleImportIssueYear(value),
    TitleImportIssueKind.pagesUnreadable => l10n.titleImportIssuePages(value),
    TitleImportIssueKind.costUnreadable => l10n.titleImportIssueCost(value),
    TitleImportIssueKind.copiesUnreadable => l10n.titleImportIssueCopies(value),
    TitleImportIssueKind.formatUnknown => l10n.titleImportIssueFormat(value),
  };
}
