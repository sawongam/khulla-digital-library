// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khulla/core/database/app_database.dart';
import 'package:khulla/core/money/money.dart';
import 'package:khulla/features/circulation/check_out/presentation/widgets/check_out_receipt_card.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan.dart';
import 'package:khulla/features/members/domain/models/member.dart';
import 'package:khulla/features/members/presentation/widgets/member_loans_card.dart';
import 'package:khulla/features/settings/data/library_settings_repository_impl.dart';
import 'package:khulla/features/settings/data/local_library_settings_data_source.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla/shared/presentation/cubit/library_features_cubit.dart';
import 'package:khulla_ui/khulla_ui.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  // The test font draws every character a full em wide, which overflows rows
  // that fit in the app's own.
  setUpAll(() async {
    final poppins = FontLoader(AppFonts.poppins);
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      poppins.addFont(
        rootBundle.load(
          'packages/khulla_ui/assets/fonts/Poppins/Poppins-$weight.ttf',
        ),
      );
    }
    await poppins.load();
  });

  setUp(() async => db = await openTestDatabase());
  tearDown(() => closeTestDatabase(db));

  final day = DateTime(2026, 12, 23);
  final member = Member(
    id: 'm1',
    fullName: 'Lakshmi Prasad Devkota Shrestha',
    barcode: 'MEM-1',
    memberTypeId: 't1',
    memberTypeName: 'Public',
    joinedAt: day,
    createdAt: day,
    updatedAt: day,
    loansOut: 1,
    overdueLoans: 0,
    finesOwed: Money.zero,
    borrowedAllTime: 1,
  );
  final loans = [
    Loan(
      id: 'l1',
      copyId: 'c1',
      checkedOutAt: day,
      dueAt: DateTime(2027, 1, 6),
      renewalCount: 0,
      ruleLoanPeriodDays: 14,
      ruleFinePerDay: Money.zero,
      ruleGraceDays: 0,
      ruleMaximumFine: Money.zero,
      createdAt: day,
      titleName: 'Muna Madan',
    ),
  ];

  for (final locale in ['en', 'ne']) {
    testWidgets('both slip buttons fit a phone in $locale', (tester) async {
      tester.view.physicalSize = const Size(360, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final features = LibraryFeaturesCubit(
        LibrarySettingsRepositoryImpl(LocalLibrarySettingsDataSource(db)),
      );
      var printed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: Locale(locale),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: features,
            child: Scaffold(
              body: Column(
                children: [
                  CheckOutReceiptCard(
                    checkout: (member: member, loans: loans),
                    onPrint: () => printed++,
                  ),
                  MemberLoansCard(
                    title: 'On loan now',
                    subtitle: 'Copies this member is holding',
                    loans: loans,
                    emptyTitle: '',
                    emptyBody: '',
                    onPrintSlip: () => printed++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final label = lookupAppLocalizations(Locale(locale)).loanSlipPrint;
      expect(find.text(label), findsNWidgets(2));
      await tester.tap(find.text(label).first);
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(printed, 2);
    });
  }
}
