// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/core/money/money.dart';
import 'package:khulla/core/time/calendar_days.dart';
import 'package:khulla/features/catalog/shared/domain/copy_status.dart';
import 'package:khulla/features/catalog/title/data/local_title_data_source.dart';
import 'package:khulla/features/catalog/title/domain/models/title_query.dart';
import 'package:khulla/features/members/data/local_member_data_source.dart';
import 'package:khulla/features/members/domain/models/member_query.dart';
import 'package:khulla/shared/domain/activity_window.dart';

import '../helpers/catalog_fixtures.dart';
import '../helpers/test_database.dart';

/// The weeding and follow-up filters on the title and member lists: least
/// borrowed, not borrowed recently, more than N copies, inactive members and
/// members who are often late.
void main() {
  late AppDatabase db;
  late LocalTitleDataSource titles;
  late LocalMemberDataSource members;
  late ReferenceSeed reference;

  final today = dateOnly(DateTime.now());
  final longAgo = addCalendarMonths(today, -30);

  setUp(() async {
    db = await openTestDatabase();
    titles = LocalTitleDataSource(db);
    members = LocalMemberDataSource(db);
    reference = await seedReferenceData(db);
  });

  tearDown(() => closeTestDatabase(db));

  var loanSeq = 0;
  Future<void> insertLoan({
    required String copyId,
    required String? memberId,
    required DateTime checkedOutAt,
    required DateTime dueAt,
    DateTime? returnedAt,
  }) => db
      .into(db.loans)
      .insert(
        LoansCompanion.insert(
          id: 'loan-${loanSeq++}',
          copyId: copyId,
          memberId: Value(memberId),
          checkedOutAt: checkedOutAt,
          dueAt: dueAt,
          returnedAt: Value(returnedAt),
          ruleLoanPeriodDays: 14,
          ruleFinePerDay: Money.major(5),
          ruleGraceDays: 1,
          ruleMaximumFine: Money.major(500),
          createdAt: checkedOutAt,
        ),
      );

  Future<void> backdateTitle(String id) =>
      (db.update(db.titles)..where((t) => t.id.equals(id))).write(
        TitlesCompanion(createdAt: Value(longAgo)),
      );

  Future<void> backdateMember(String id) =>
      (db.update(db.members)..where((m) => m.id.equals(id))).write(
        MembersCompanion(joinedAt: Value(longAgo)),
      );

  Future<void> addCopy(String titleId, String barcode) {
    final now = DateTime.now();
    return db
        .into(db.copies)
        .insert(
          CopiesCompanion.insert(
            id: 'copy-$barcode',
            titleId: titleId,
            barcode: barcode,
            status: CopyStatus.available,
            acquiredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  group('titles', () {
    test('count every loan and sort least borrowed first', () async {
      final popular = await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        title: 'Popular',
      );
      await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        barcode: 'TEST-002',
        title: 'Unread',
      );
      for (var i = 0; i < 2; i++) {
        await insertLoan(
          copyId: popular.copyId,
          memberId: null,
          checkedOutAt: addCalendarDays(today, -20 + i),
          dueAt: addCalendarDays(today, -6 + i),
          returnedAt: addCalendarDays(today, -7 + i),
        );
      }

      final result = await titles.findTitles(
        const TitleQuery(sortColumn: 'loans', sortAscending: true),
      );

      expect(result.items.map((t) => t.title), ['Unread', 'Popular']);
      expect(result.items.map((t) => t.loanCount), [0, 2]);
    });

    test(
      'not borrowed within a window skips recent loans and new titles',
      () async {
        final quiet = await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          title: 'Quiet',
        );
        final busy = await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          barcode: 'TEST-002',
          title: 'Busy',
        );
        final neverOut = await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          barcode: 'TEST-003',
          title: 'Never out',
        );
        // Added this week: nobody has had the chance to borrow it yet.
        await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          barcode: 'TEST-004',
          title: 'Just added',
        );
        for (final id in [quiet.titleId, busy.titleId, neverOut.titleId]) {
          await backdateTitle(id);
        }
        await insertLoan(
          copyId: quiet.copyId,
          memberId: null,
          checkedOutAt: addCalendarMonths(today, -20),
          dueAt: addCalendarMonths(today, -19),
          returnedAt: addCalendarMonths(today, -19),
        );
        await insertLoan(
          copyId: busy.copyId,
          memberId: null,
          checkedOutAt: addCalendarDays(today, -10),
          dueAt: addCalendarDays(today, 4),
        );

        final result = await titles.findTitles(
          const TitleQuery(
            notBorrowedWithin: ActivityWindow.oneYear,
            sortColumn: 'title',
            sortAscending: true,
          ),
        );

        expect(result.items.map((t) => t.title), ['Never out', 'Quiet']);
        expect(result.totalCount, 2);
      },
    );

    test('more than N copies counts only copies still on the shelf', () async {
      final many = await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        title: 'Many',
      );
      await addCopy(many.titleId, 'MANY-2');
      await addCopy(many.titleId, 'MANY-3');
      final withdrawn = await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        barcode: 'TEST-002',
        title: 'Withdrawn',
      );
      await addCopy(withdrawn.titleId, 'WD-2');
      await addCopy(withdrawn.titleId, 'WD-3');
      await (db.update(db.copies)..where(
            (c) =>
                c.titleId.equals(withdrawn.titleId) &
                c.barcode.isIn(['WD-2', 'WD-3']),
          ))
          .write(CopiesCompanion(archivedAt: Value(DateTime.now())));

      final result = await titles.findTitles(
        const TitleQuery(copiesMoreThan: 2),
      );

      expect(result.items.map((t) => t.title), ['Many']);
    });

    test('an unlimited query returns every match for an export', () async {
      for (var i = 0; i < 12; i++) {
        await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          barcode: 'BULK-$i',
          title: 'Bulk $i',
        );
      }

      final result = await titles.findTitles(const TitleQuery(limit: -1));

      expect(result.items, hasLength(12));
    });
  });

  group('members', () {
    test('inactive within a window skips recent borrowers, current holders '
        'and new members', () async {
      final copy = await seedTitleWithCopy(db, formatId: reference.formatId);
      final second = await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        barcode: 'TEST-002',
      );
      final idle = await seedMember(
        db,
        memberTypeId: reference.memberTypeId,
        fullName: 'Idle',
      );
      final recent = await seedMember(
        db,
        memberTypeId: reference.memberTypeId,
        barcode: 'MEM-002',
        fullName: 'Recent',
      );
      final holder = await seedMember(
        db,
        memberTypeId: reference.memberTypeId,
        barcode: 'MEM-003',
        fullName: 'Holder',
      );
      await seedMember(
        db,
        memberTypeId: reference.memberTypeId,
        barcode: 'MEM-004',
        fullName: 'New',
      );
      for (final id in [idle.memberId, recent.memberId, holder.memberId]) {
        await backdateMember(id);
      }
      await insertLoan(
        copyId: copy.copyId,
        memberId: idle.memberId,
        checkedOutAt: addCalendarMonths(today, -20),
        dueAt: addCalendarMonths(today, -19),
        returnedAt: addCalendarMonths(today, -19),
      );
      await insertLoan(
        copyId: copy.copyId,
        memberId: recent.memberId,
        checkedOutAt: addCalendarDays(today, -30),
        dueAt: addCalendarDays(today, -16),
        returnedAt: addCalendarDays(today, -18),
      );
      // Out for two years and never brought back: still holding a book.
      await insertLoan(
        copyId: second.copyId,
        memberId: holder.memberId,
        checkedOutAt: addCalendarMonths(today, -24),
        dueAt: addCalendarMonths(today, -23),
      );

      final result = await members.findMembers(
        const MemberQuery(inactiveWithin: ActivityWindow.oneYear),
      );

      expect(result.items.map((m) => m.fullName), ['Idle']);
      expect(result.totalCount, 1);
    });

    test(
      'often late counts late returns and loans still out past due',
      () async {
        final copy = await seedTitleWithCopy(db, formatId: reference.formatId);
        final late = await seedMember(
          db,
          memberTypeId: reference.memberTypeId,
          fullName: 'Late',
        );
        final punctual = await seedMember(
          db,
          memberTypeId: reference.memberTypeId,
          barcode: 'MEM-002',
          fullName: 'Punctual',
        );
        // Two returned a day after the due date, one still out past it.
        for (var i = 0; i < 2; i++) {
          final due = addCalendarDays(today, -40 + i * 10);
          await insertLoan(
            copyId: copy.copyId,
            memberId: late.memberId,
            checkedOutAt: addCalendarDays(due, -14),
            dueAt: due,
            returnedAt: addCalendarDays(due, 1).add(const Duration(hours: 10)),
          );
        }
        await insertLoan(
          copyId: copy.copyId,
          memberId: late.memberId,
          checkedOutAt: addCalendarDays(today, -20),
          dueAt: addCalendarDays(today, -6),
        );
        // Returned on the due date itself, late in the day: on time.
        final due = addCalendarDays(today, -50);
        await insertLoan(
          copyId: copy.copyId,
          memberId: punctual.memberId,
          checkedOutAt: addCalendarDays(due, -14),
          dueAt: due,
          returnedAt: due.add(const Duration(hours: 23)),
        );

        final three = await members.findMembers(
          const MemberQuery(lateLoansAtLeast: 3),
        );
        final four = await members.findMembers(
          const MemberQuery(lateLoansAtLeast: 4),
        );
        final one = await members.findMembers(
          const MemberQuery(lateLoansAtLeast: 1),
        );

        expect(three.items.map((m) => m.fullName), ['Late']);
        expect(four.items, isEmpty);
        expect(one.items.map((m) => m.fullName), ['Late']);
      },
    );
  });
}
