// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:khulla/features/members/domain/models/member.dart';
import 'package:khulla/shared/domain/activity_window.dart';

part 'member_query.freezed.dart';

/// Filters and paging for the member list.
///
/// Quick filters ([withLoans], [owesFines], [suspended], [expiring]) map to
/// SQL predicates on aggregates and expiry dates. [archived] swaps the list
/// to the members who have left the register instead of hiding them.
@freezed
abstract class MemberQuery with _$MemberQuery {
  const factory MemberQuery({
    @Default('') String search,
    @Default(false) bool withLoans,
    @Default(false) bool owesFines,
    @Default(false) bool suspended,
    @Default(false) bool expiring,

    /// Only members who have not checked anything out or brought anything
    /// back inside this window, hold nothing now, and joined before it
    /// opened. Null leaves the filter off.
    ActivityWindow? inactiveWithin,

    /// Only members with at least this many late loans - returned after the
    /// due date, or still out past it. Null leaves the filter off.
    int? lateLoansAtLeast,
    @Default(false) bool archived,
    @Default('createdAt') String sortColumn,
    @Default(false) bool sortAscending,
    @Default(0) int offset,
    @Default(8) int limit,
  }) = _MemberQuery;
}

typedef MemberListResult = ({List<Member> items, int totalCount});
