// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/core/money/money.dart';
import 'package:khulla/features/catalog/shared/domain/copy_condition.dart';
import 'package:khulla/features/circulation/fine/domain/models/fine_query.dart';
import 'package:khulla/features/circulation/loan/data/loan_slip_printer.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan_query.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan_slip.dart';
import 'package:khulla/features/circulation/shared/domain/circulation_repository.dart';
import 'package:khulla/features/circulation/shared/domain/fine_reason.dart';
import 'package:khulla/features/members/domain/member_repository.dart';
import 'package:khulla/features/members/presentation/cubit/member_detail_state.dart';
import 'package:khulla/shared/models/load_status.dart';

/// A single member with open loans, history and outstanding fines.
///
/// Page-scoped `@injectable` cubit for the member detail page. Reads from
/// [MemberRepository] and [CirculationRepository] emit into state; [removeMember]
/// rethrows so the confirming dialog can toast.
@injectable
class MemberDetailCubit extends Cubit<MemberDetailState> {
  MemberDetailCubit(this._members, this._circulation, this._slipPrinter)
    : super(const MemberDetailState());

  final MemberRepository _members;
  final CirculationRepository _circulation;
  final LoanSlipPrinter _slipPrinter;

  /// Loads the member, open loans, returned loans and unpaid fines.
  Future<void> loadMember(String id) async {
    emit(state.copyWith(status: LoadStatus.loading, error: null));
    try {
      final member = await _members.findMember(id);
      if (isClosed) return;
      if (member == null) {
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            error: const NotFoundException.because(
              AppErrorReason.memberNotFound,
            ),
          ),
        );
        return;
      }
      final openResult = await _circulation.findOpenLoans(
        LoanQuery(memberId: id, openOnly: true, limit: 100),
      );
      if (isClosed) return;
      final historyResult = await _circulation.findLoans(
        LoanQuery(memberId: id, limit: 100),
      );
      if (isClosed) return;
      final finesResult = await _circulation.findFines(
        FineQuery(memberId: id, outstandingOnly: true, limit: 100),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoadStatus.loaded,
          member: member,
          openLoans: openResult.items,
          historyLoans: [
            for (final loan in historyResult.items)
              if (loan.returnedAt != null) loan,
          ],
          fines: finesResult.items,
          error: null,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.failure, error: error));
    }
  }

  /// Deletes the member. Rethrows on failure - the confirming dialog toasts.
  Future<void> removeMember(String id) async {
    await _members.removeMember(id);
  }

  /// Archives the member. Rethrows on failure - the confirming dialog toasts.
  Future<void> archiveMember(String id) async {
    await _members.archiveMember(id);
  }

  /// Brings an archived member back and reloads the record. Rethrows on failure.
  Future<void> restoreMember(String id) async {
    await _members.restoreMember(id);
    if (isClosed) return;
    await loadMember(id);
  }

  /// Records full payment on one fine and reloads the member. Rethrows on failure.
  Future<void> collectFine(String memberId, String fineId) async {
    await _circulation.collectFine(fineId);
    if (isClosed) return;
    await loadMember(memberId);
  }

  /// Writes off one fine and reloads the member. Rethrows on failure.
  Future<void> waiveFine(String memberId, String fineId) async {
    await _circulation.waiveFine(fineId);
    if (isClosed) return;
    await loadMember(memberId);
  }

  /// Checks one of the member's copies back in from their record, the way the
  /// loans list does: condition good, any fine assessed as usual. Rethrows on
  /// failure.
  Future<void> returnCopy(String memberId, String barcode) async {
    await _circulation.returnCopy(
      barcode: barcode.trim(),
      condition: CopyCondition.good,
    );
    if (isClosed) return;
    await loadMember(memberId);
  }

  /// Opens the print dialog for [slip]. Returns false when it was dismissed;
  /// rethrows on failure.
  Future<bool> printLoanSlip(LoanSlip slip) => _slipPrinter.printSlip(slip);

  /// Charges a one-off fine by hand and reloads the member. Rethrows on failure.
  Future<void> chargeFine(
    String memberId,
    FineReason reason,
    Money amount,
    String? note,
  ) async {
    await _circulation.chargeFine(
      memberId: memberId,
      reason: reason,
      amount: amount,
      note: note,
    );
    if (isClosed) return;
    await loadMember(memberId);
  }

  /// Suspends membership and reloads the record. Rethrows on failure.
  Future<void> suspendMember(String id) async {
    await _members.suspendMember(id);
    if (isClosed) return;
    await loadMember(id);
  }

  /// Clears suspension and reloads the record. Rethrows on failure.
  Future<void> unsuspendMember(String id) async {
    await _members.unsuspendMember(id);
    if (isClosed) return;
    await loadMember(id);
  }

  /// Extends membership from the current expiry. Rethrows on failure.
  Future<void> renewMembership(String id) async {
    await _members.renewMembership(id);
    if (isClosed) return;
    await loadMember(id);
  }
}
