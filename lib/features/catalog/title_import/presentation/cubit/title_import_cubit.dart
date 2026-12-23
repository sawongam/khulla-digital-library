// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title_import/domain/models/import_workbook.dart';
import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_columns.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_repository.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';
import 'package:khulla/features/catalog/title_import/presentation/cubit/title_import_state.dart';
import 'package:khulla/shared/domain/reference_data_repository.dart';

/// Reads a book list, lets its columns be matched, and imports it.
///
/// Every change to the choices re-checks the whole file, so what the dialog
/// shows is always what [importTitles] is about to do. All failures are
/// emitted and rethrown: each one answers something the librarian pressed.
@injectable
class TitleImportCubit extends Cubit<TitleImportState> {
  TitleImportCubit(this._repository, this._referenceData)
    : super(const TitleImportState());

  final TitleImportRepository _repository;
  final ReferenceDataRepository _referenceData;

  /// Counts checks, so a slow one cannot overwrite the result of a later one.
  int _checks = 0;

  /// Asks for a file, reads it and matches its columns. Keeps the current
  /// file when the picker is cancelled or the new one cannot be read.
  Future<void> pickWorkbook() async {
    emit(state.copyWith(isReading: true, error: null));
    try {
      final workbook = await _repository.pickWorkbook();
      if (isClosed) return;
      if (workbook == null) {
        emit(state.copyWith(isReading: false));
        return;
      }
      final formats = await _referenceData.findActiveFormats();
      if (isClosed) return;
      emit(
        state.copyWith(
          isReading: false,
          workbook: workbook,
          formats: formats,
          defaultFormatId: state.defaultFormatId ?? formats.firstOrNull?.id,
        ),
      );
      await sheetChanged(_likeliestSheet(workbook));
    } on AppException catch (error) {
      if (isClosed) rethrow;
      emit(state.copyWith(isReading: false, error: error));
      rethrow;
    }
  }

  Future<void> sheetChanged(int index) {
    final sheet = state.workbook!.sheets[index];
    emit(
      state.copyWith(
        sheetIndex: index,
        columns: matchImportColumns(sheet.rows[findImportHeadingRow(sheet)]),
      ),
    );
    return _checkImport();
  }

  /// Reads [field] from [column], or from nowhere when null.
  Future<void> columnChanged(TitleImportField field, int? column) {
    final columns = {...state.columns};
    if (column == null) {
      columns.remove(field);
    } else {
      // One column cannot be two things; the newer choice is the meant one.
      columns
        ..removeWhere((_, index) => index == column)
        ..[field] = column;
    }
    emit(state.copyWith(columns: columns));
    return _checkImport();
  }

  Future<void> defaultFormatChanged(String formatId) {
    emit(state.copyWith(defaultFormatId: formatId));
    return _checkImport();
  }

  /// Writes the titles and copies, all or none.
  Future<TitleImportResult> importTitles() async {
    emit(state.copyWith(isImporting: true, error: null));
    try {
      final result = await _repository.importTitles(_request);
      if (isClosed) return result;
      emit(state.copyWith(isImporting: false));
      return result;
    } on AppException catch (error) {
      if (isClosed) rethrow;
      emit(state.copyWith(isImporting: false, error: error));
      rethrow;
    }
  }

  Future<void> _checkImport() async {
    final check = ++_checks;
    if (!state.hasTitleColumn || state.defaultFormatId == null) {
      emit(state.copyWith(isChecking: false, plan: null, error: null));
      return;
    }
    emit(state.copyWith(isChecking: true, error: null));
    try {
      final plan = await _repository.previewImport(_request);
      if (isClosed || check != _checks) return;
      emit(state.copyWith(isChecking: false, plan: plan));
    } on AppException catch (error) {
      if (isClosed || check != _checks) return;
      emit(state.copyWith(isChecking: false, plan: null, error: error));
      rethrow;
    }
  }

  TitleImportRequest get _request => (
    sheet: state.sheet!,
    columns: state.columns,
    formats: state.formats,
    defaultFormatId: state.defaultFormatId!,
  );

  /// The first sheet with a title column, since a workbook may open on a
  /// cover page.
  int _likeliestSheet(ImportWorkbook workbook) {
    final index = workbook.sheets.indexWhere(
      (sheet) => matchImportColumns(
        sheet.rows[findImportHeadingRow(sheet)],
      ).containsKey(TitleImportField.title),
    );
    return index < 0 ? 0 : index;
  }
}
