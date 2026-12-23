// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/core/format/app_date_format.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan_slip.dart';
import 'package:khulla/features/members/domain/models/member.dart';
import 'package:khulla/l10n/l10n.dart';

/// The slip handed to [member] for [loans], dated today.
LoanSlip loanSlipFor(
  AppLocalizations l10n, {
  required Member member,
  required List<Loan> loans,
}) => LoanSlip(
  heading: l10n.loanSlipHeading,
  details: [
    l10n.loanSlipMember(member.fullName),
    l10n.loanSlipCard(member.barcode),
    l10n.loanSlipDate(AppDateFormat.format(DateTime.now())),
  ],
  books: [
    for (final loan in loans)
      (
        title: loan.titleName ?? l10n.commonNotSet,
        detail: [
          l10n.loanSlipDue(loan.dueOn),
          ?loan.barcode,
        ].join(' · '),
      ),
  ],
  footer: [
    l10n.loanSlipCount(loans.length),
    l10n.loanSlipFooter,
  ],
);
