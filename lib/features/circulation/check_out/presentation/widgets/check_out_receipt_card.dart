// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/core/format/app_date_format.dart';
import 'package:khulla/features/circulation/check_out/presentation/cubit/check_out_state.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla/shared/components/section_card.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// The checkout that just went through, with its slip one press away.
///
/// Stays until the next member is chosen, so a desk that prints no slips is
/// never made to dismiss anything.
class CheckOutReceiptCard extends StatelessWidget {
  const CheckOutReceiptCard({
    required this.checkout,
    required this.onPrint,
    super.key,
  });

  final CompletedCheckout checkout;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SectionCard(
      title: l10n.checkOutSuccess,
      icon: AppIcons.printer,
      trailing: AppButton(
        variant: AppButtonVariant.outline,
        onPressed: onPrint,
        child: Text(l10n.loanSlipPrint),
      ),
      child: Text(
        l10n.checkOutReceiptSummary(
          checkout.loans.length,
          checkout.member.fullName,
          AppDateFormat.format(checkout.loans.first.dueAt),
        ),
      ),
    );
  }
}
