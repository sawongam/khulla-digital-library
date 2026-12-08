// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/members/domain/models/member_query.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla/shared/domain/activity_window.dart';
import 'package:khulla/shared/presentation/cubit/library_features_context.dart';
import 'package:khulla/shared/utils/activity_window_l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// Search plus the desk's four questions of the register - who is holding
/// something, who owes something, whose card is expiring or stopped working -
/// and two for clearing it out: who has gone quiet, and who keeps bringing
/// books back late.
///
/// Dumb by design: the page owns the query and wires every control
/// back to its cubit.
class MemberListToolbar extends StatelessWidget {
  const MemberListToolbar({
    required this.searchController,
    required this.query,
    required this.isFiltered,
    required this.onSearchChanged,
    required this.onWithLoansChanged,
    required this.onOwesFinesChanged,
    required this.onExpiringChanged,
    required this.onSuspendedChanged,
    required this.onInactiveWithinChanged,
    required this.onLateLoansAtLeastChanged,
    required this.onArchivedChanged,
    required this.onClearFilters,
    required this.onExport,
    super.key,
  });

  /// The thresholds the "often late" filter offers.
  static const List<int> lateThresholds = [2, 3, 5, 10];

  final TextEditingController searchController;
  final MemberQuery query;
  final bool isFiltered;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<bool> onWithLoansChanged;
  final ValueChanged<bool> onOwesFinesChanged;
  final ValueChanged<bool> onExpiringChanged;
  final ValueChanged<bool> onSuspendedChanged;
  final ValueChanged<ActivityWindow?> onInactiveWithinChanged;
  final ValueChanged<int?> onLateLoansAtLeastChanged;
  final ValueChanged<bool> onArchivedChanged;
  final VoidCallback onClearFilters;

  /// Writes the filtered register to a CSV. Null hides the action - there is
  /// nothing to export.
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppToolbar(
      search: AppSearchField(
        hintText: l10n.membersSearchHint,
        clearTooltip: l10n.commonClearSearch,
        controller: searchController,
        onChanged: onSearchChanged,
      ),
      filters: [
        AppFilterChip(
          label: l10n.membersFilterWithLoans,
          icon: AppIcons.transfer,
          selected: query.withLoans,
          onSelected: onWithLoansChanged,
        ),
        if (context.chargesFines)
          AppFilterChip(
            label: l10n.membersFilterOwesFines,
            icon: AppIcons.wallet,
            tone: AppStatusTone.danger,
            selected: query.owesFines,
            onSelected: onOwesFinesChanged,
          ),
        AppFilterChip(
          label: l10n.membersFilterExpiring,
          icon: AppIcons.clock,
          tone: AppStatusTone.warning,
          selected: query.expiring,
          onSelected: onExpiringChanged,
        ),
        AppFilterChip(
          label: l10n.membersFilterSuspended,
          icon: AppIcons.blocked,
          tone: AppStatusTone.danger,
          selected: query.suspended,
          onSelected: onSuspendedChanged,
        ),
        AppFilterMenuChip<ActivityWindow>(
          label: l10n.membersFilterInactive,
          icon: AppIcons.calendar,
          options: ActivityWindow.values,
          optionLabel: (window) => window.label(l10n),
          selectedLabel: (window) =>
              l10n.membersFilterInactiveFor(window.label(l10n)),
          value: query.inactiveWithin,
          onChanged: onInactiveWithinChanged,
          clearLabel: l10n.commonRemoveFilter,
        ),
        AppFilterMenuChip<int>(
          label: l10n.membersFilterOftenLate,
          icon: AppIcons.warning,
          tone: AppStatusTone.danger,
          options: lateThresholds,
          optionLabel: l10n.membersFilterLateAtLeast,
          selectedLabel: l10n.membersFilterLateAtLeast,
          value: query.lateLoansAtLeast,
          onChanged: onLateLoansAtLeastChanged,
          clearLabel: l10n.commonRemoveFilter,
        ),
        AppFilterChip(
          label: l10n.membersFilterArchived,
          icon: AppIcons.inventory,
          selected: query.archived,
          onSelected: onArchivedChanged,
        ),
      ],
      actions: [
        if (isFiltered)
          AppTextButton(
            onPressed: onClearFilters,
            child: Text(l10n.commonClearFilters),
          ),
        if (onExport case final export?)
          AppTextButton(
            onPressed: export,
            child: Text(l10n.commonExportCsv),
          ),
      ],
    );
  }
}
