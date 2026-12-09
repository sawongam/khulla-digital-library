// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/features/catalog/title/domain/models/title.dart';
import 'package:khulla/features/catalog/title/domain/models/title_query.dart';
import 'package:khulla/features/catalog/title/domain/title_repository.dart';
import 'package:khulla/features/catalog/title/presentation/cubit/title/title_state.dart';
import 'package:khulla/shared/domain/activity_window.dart';
import 'package:khulla/shared/models/load_status.dart';

/// The titles list: search, filters, sort and pagination.
///
/// Page-scoped `@injectable` cubit for the title list page. Delegates reads to
/// [TitleRepository]; [loadTitles] failures emit into [TitleState.error].
@injectable
class TitleCubit extends Cubit<TitleState> {
  TitleCubit(this._repository) : super(const TitleState());

  final TitleRepository _repository;

  /// Fetches the current page of titles using [TitleState.query].
  ///
  /// Failures are emitted into state and swallowed - the list screen already
  /// watches [TitleState.error].
  Future<void> loadTitles() async {
    emit(
      state.copyWith(status: state.status.forCollectionFetch(), error: null),
    );
    try {
      final result = await _repository.findTitles(state.query);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoadStatus.loaded,
          titles: result.items,
          totalCount: result.totalCount,
          error: null,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.failure, error: error));
    }
  }

  void searchChanged(String value) {
    emit(
      state.copyWith(
        query: state.query.copyWith(search: value, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  void formatFilterChanged(String? formatId) {
    emit(
      state.copyWith(
        query: state.query.copyWith(formatId: formatId, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  void availableOnlyChanged(bool value) {
    emit(
      state.copyWith(
        query: state.query.copyWith(availableOnly: value, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  void notBorrowedWithinChanged(ActivityWindow? window) {
    emit(
      state.copyWith(
        query: state.query.copyWith(notBorrowedWithin: window, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  void copiesMoreThanChanged(int? count) {
    emit(
      state.copyWith(
        query: state.query.copyWith(copiesMoreThan: count, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  /// Every title the current filters and sort match, not just this page -
  /// what the list's CSV export writes. Rethrows: the caller awaits the rows.
  Future<List<Title>> loadTitlesForExport() async {
    final result = await _repository.findTitles(
      state.query.copyWith(offset: 0, limit: -1),
    );
    return result.items;
  }

  void archivedChanged(bool value) {
    emit(
      state.copyWith(
        query: state.query.copyWith(archived: value, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  /// Brings an archived title back and reloads the list. Rethrows on failure.
  Future<void> restoreTitle(String id) async {
    await _repository.restoreTitle(id);
    if (isClosed) return;
    await loadTitles();
  }

  void sortChanged(String columnId, bool ascending) {
    emit(
      state.copyWith(
        query: state.query.copyWith(
          sortColumn: columnId,
          sortAscending: ascending,
          offset: 0,
        ),
      ),
    );
    unawaited(loadTitles());
  }

  void clearFilters() {
    emit(
      state.copyWith(
        query: TitleQuery(limit: state.query.limit),
      ),
    );
    unawaited(loadTitles());
  }

  void limitChanged(int limit) {
    if (state.query.limit == limit) return;
    emit(
      state.copyWith(
        query: state.query.copyWith(limit: limit, offset: 0),
      ),
    );
    unawaited(loadTitles());
  }

  void pageChanged(int page) {
    emit(
      state.copyWith(
        query: state.query.copyWith(
          offset: page * state.query.limit,
        ),
      ),
    );
    unawaited(loadTitles());
  }
}
