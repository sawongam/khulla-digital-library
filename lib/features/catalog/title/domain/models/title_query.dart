// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:khulla/features/catalog/title/domain/models/title.dart';
import 'package:khulla/shared/domain/activity_window.dart';

part 'title_query.freezed.dart';

/// Filters and paging for the title list and OPAC-style search.
///
/// [search] matches the denormalized `search_text` column; [availableOnly]
/// hides titles with no copies on shelf; [archived] lists archived titles
/// instead of the live ones.
@freezed
abstract class TitleQuery with _$TitleQuery {
  const factory TitleQuery({
    @Default('') String search,
    String? formatId,
    @Default(false) bool availableOnly,

    /// Only titles no copy of which has been checked out inside this window
    /// - and that were in the catalogue before it opened, so a title added
    /// last week is not "unused". Null leaves the filter off.
    ActivityWindow? notBorrowedWithin,

    /// Only titles holding more than this many copies on the shelf
    /// (archived copies do not count). Null leaves the filter off.
    int? copiesMoreThan,
    @Default(false) bool archived,
    @Default('createdAt') String sortColumn,
    @Default(false) bool sortAscending,
    @Default(0) int offset,
    @Default(8) int limit,
  }) = _TitleQuery;
}

typedef TitleListResult = ({List<Title> items, int totalCount});
