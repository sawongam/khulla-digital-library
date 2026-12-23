// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title/domain/models/title_format.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_columns.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';

part 'title_import_state.freezed.dart';

/// The bulk import: the chosen file, how its columns are read, and what
/// importing it would do.
///
/// [workbook] is null until a file is chosen. [plan] is null while there is
/// no title column to read, and is kept on screen while a changed column is
/// being re-checked ([isChecking]).
@freezed
abstract class TitleImportState with _$TitleImportState {
  const factory TitleImportState({
    @Default(<TitleFormat>[]) List<TitleFormat> formats,
    String? defaultFormatId,
    ImportWorkbook? workbook,
    @Default(0) int sheetIndex,
    @Default(<TitleImportField, int>{}) TitleImportColumns columns,
    TitleImportPlan? plan,
    @Default(false) bool isReading,
    @Default(false) bool isChecking,
    @Default(false) bool isImporting,
    AppException? error,
  }) = _TitleImportState;

  const TitleImportState._();

  ImportSheet? get sheet => workbook?.sheets[sheetIndex];

  /// The row naming the sheet's columns.
  ImportRow? get headingRow {
    final current = sheet;
    return current == null ? null : current.rows[findImportHeadingRow(current)];
  }

  bool get hasTitleColumn => columns.containsKey(TitleImportField.title);

  bool get canImport =>
      !isChecking && !isImporting && !isReading && plan?.isEmpty == false;
}
