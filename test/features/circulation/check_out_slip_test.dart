// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/features/catalog/copy/data/copy_repository_impl.dart';
import 'package:khulla/features/catalog/copy/data/local_copy_data_source.dart';
import 'package:khulla/features/circulation/check_out/presentation/cubit/check_out_cubit.dart';
import 'package:khulla/features/circulation/fine/data/local_fine_data_source.dart';
import 'package:khulla/features/circulation/loan/data/loan_slip_printer.dart';
import 'package:khulla/features/circulation/loan/data/local_loan_data_source.dart';
import 'package:khulla/features/circulation/loan/presentation/cubit/loan_list_cubit.dart';
import 'package:khulla/features/circulation/reservation/data/local_reservation_data_source.dart';
import 'package:khulla/features/circulation/shared/data/circulation_repository_impl.dart';
import 'package:khulla/features/members/data/local_member_data_source.dart';
import 'package:khulla/features/members/data/local_member_type_data_source.dart';
import 'package:khulla/features/members/data/member_repository_impl.dart';
import 'package:khulla/features/settings/data/library_settings_repository_impl.dart';
import 'package:khulla/features/settings/data/loan_rules_repository_impl.dart';
import 'package:khulla/features/settings/data/local_library_settings_data_source.dart';
import 'package:khulla/features/settings/data/local_loan_rules_data_source.dart';

import '../../helpers/catalog_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_session.dart';

void main() {
  late AppDatabase db;
  late CirculationRepositoryImpl circulation;
  late CheckOutCubit desk;
  late ReferenceSeed reference;

  setUp(() async {
    db = await openTestDatabase();
    final session = await openTestSession(db);
    await signInTestStaff(db, session);
    reference = await seedReferenceData(db);
    circulation = CirculationRepositoryImpl(
      db,
      LocalLoanDataSource(db),
      LocalFineDataSource(db),
      LocalReservationDataSource(db),
      session,
    );
    desk = CheckOutCubit(
      circulation,
      CopyRepositoryImpl(LocalCopyDataSource(db)),
      MemberRepositoryImpl(
        LocalMemberDataSource(db),
        LocalMemberTypeDataSource(db),
        LoanRulesRepositoryImpl(LocalLoanRulesDataSource(db)),
      ),
      LoanSlipPrinter(
        LibrarySettingsRepositoryImpl(LocalLibrarySettingsDataSource(db)),
      ),
    );
  });

  tearDown(() async {
    await desk.close();
    await closeTestDatabase(db);
  });

  test('a checkout stays printable until the next member is chosen', () async {
    for (final barcode in ['B-1', 'B-2']) {
      await seedTitleWithCopy(
        db,
        formatId: reference.formatId,
        barcode: barcode,
        title: 'Title $barcode',
      );
    }
    final member = await seedMember(db, memberTypeId: reference.memberTypeId);

    await desk.lookupMember(member.barcode);
    await desk.addCopyByBarcode('B-1');
    await desk.addCopyByBarcode('B-2');
    await desk.checkOutCopies();

    final done = desk.state.lastCheckout!;
    expect(desk.state.member, isNull);
    expect(desk.state.basket, isEmpty);
    expect(done.member.id, member.memberId);
    expect(done.loans.map((loan) => loan.titleName), [
      'Title B-1',
      'Title B-2',
    ]);

    await desk.lookupMember(member.barcode);
    expect(desk.state.lastCheckout, isNull);
  });

  test(
    'the export holds every open loan with the contact details',
    () async {
      final member = await seedMember(db, memberTypeId: reference.memberTypeId);
      await (db.update(
        db.members,
      )..where((row) => row.id.equals(member.memberId))).write(
        const MembersCompanion(
          email: Value('sita@example.com'),
          phone: Value('9800000000'),
          sendNotices: Value(false),
        ),
      );
      for (final barcode in ['B-1', 'B-2', 'B-3']) {
        await seedTitleWithCopy(
          db,
          formatId: reference.formatId,
          barcode: barcode,
        );
        await circulation.checkOutCopy(
          memberId: member.memberId,
          barcode: barcode,
        );
      }
      final list = LoanListCubit(circulation)..limitChanged(1);
      addTearDown(list.close);

      final loans = await list.loadLoansForExport();

      expect(loans, hasLength(3));
      expect(loans.first.memberBarcode, member.barcode);
      expect(loans.first.memberEmail, 'sita@example.com');
      expect(loans.first.memberPhone, '9800000000');
      expect(loans.first.memberSendNotices, isFalse);
    },
  );
}
