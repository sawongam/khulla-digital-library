// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khulla/core/di/injection.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/core/feedback/app_toast.dart';
import 'package:khulla/core/files/save_csv_file.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_field.dart';
import 'package:khulla/features/catalog/title_import/presentation/cubit/title_import_cubit.dart';
import 'package:khulla/features/catalog/title_import/presentation/cubit/title_import_state.dart';
import 'package:khulla/features/catalog/title_import/presentation/title_import_labels.dart';
import 'package:khulla/features/catalog/title_import/presentation/widgets/title_import_columns_section.dart';
import 'package:khulla/features/catalog/title_import/presentation/widgets/title_import_intro.dart';
import 'package:khulla/features/catalog/title_import/presentation/widgets/title_import_issues.dart';
import 'package:khulla/features/catalog/title_import/presentation/widgets/title_import_preview.dart';
import 'package:khulla/features/catalog/title_import/presentation/widgets/title_import_totals.dart';
import 'package:khulla/l10n/l10n.dart';
import 'package:khulla/shared/utils/app_exception_l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// Imports a whole book list from a spreadsheet.
///
/// One modal in two steps: choose a file, then match its columns above a
/// live preview of what will be written. Pops true once something was
/// imported.
class TitleImportDialog extends StatelessWidget {
  const TitleImportDialog({super.key});

  static Future<bool?> show(BuildContext context) => AppFormModal.show<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => getIt<TitleImportCubit>(),
      child: const TitleImportDialog(),
    ),
  );

  /// Runs one of the cubit's actions, answering a failure with a toast.
  Future<void> _attempt(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l10n = context.l10n;
    try {
      await action();
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppToast.error(context, message: error.localizedMessage(l10n));
    }
  }

  Future<void> _saveTemplate(BuildContext context) async {
    final l10n = context.l10n;
    final saved = await saveCsvFile(
      filename: '${l10n.titleImportTemplateFilename}.csv',
      header: [for (final field in TitleImportField.values) field.label(l10n)],
      rows: const [],
    );
    if (saved == null || !context.mounted) return;
    AppToast.success(
      context,
      message: l10n.titleImportTemplateSaved,
      description: saved.path,
    );
  }

  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final result = await context.read<TitleImportCubit>().importTitles();
    if (!context.mounted) return;
    AppToast.success(
      context,
      message: l10n.titleImportDone(result.titleCount),
      description: l10n.titleImportDoneCopies(result.copyCount),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<TitleImportCubit>();

    return BlocBuilder<TitleImportCubit, TitleImportState>(
      builder: (context, state) {
        final workbook = state.workbook;
        final plan = state.plan;
        void pick() => unawaited(_attempt(context, cubit.pickWorkbook));

        // The import finishes whether or not anyone is watching, so leaving
        // half way would only hide how it went.
        return PopScope(
          canPop: !state.isImporting,
          child: AppFormModal(
            title: l10n.titleImportHeading,
            description: workbook == null
                ? l10n.titleImportIntro
                : workbook.fileName,
            width: AppDialogWidth.xxxl,
            actions: [
              AppDialog.secondaryAction(
                context: context,
                label: l10n.commonCancel,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              if (workbook == null)
                AppDialog.primaryAction(
                  context: context,
                  label: l10n.titleImportChooseFile,
                  isLoading: state.isReading,
                  onPressed: pick,
                )
              else
                AppButton(
                  isLoading: state.isImporting,
                  onPressed: state.canImport
                      ? () => unawaited(
                          _attempt(context, () => _import(context)),
                        )
                      : null,
                  child: Text(
                    plan == null || plan.isEmpty
                        ? l10n.titleImportAction
                        : plan.newTitleCount > 0
                        ? l10n.titleImportSubmitTitles(plan.newTitleCount)
                        : l10n.titleImportSubmit(plan.copyCount),
                  ),
                ),
            ],
            children: workbook == null
                ? [
                    TitleImportIntro(
                      onSaveTemplate: () => unawaited(
                        _attempt(context, () => _saveTemplate(context)),
                      ),
                    ),
                  ]
                : [
                    if (plan != null)
                      TitleImportTotals(plan: plan)
                    else if (!state.hasTitleColumn)
                      Text(
                        l10n.titleImportNeedsTitle,
                        style: context.textTheme.bodyMedium,
                      )
                    else if (state.isChecking)
                      const Center(child: AppSpinner()),
                    TitleImportColumnsSection(
                      state: state,
                      onChooseAnother: pick,
                      onSheetChanged: (index) => unawaited(
                        _attempt(context, () => cubit.sheetChanged(index)),
                      ),
                      onColumnChanged: (field, column) => unawaited(
                        _attempt(
                          context,
                          () => cubit.columnChanged(field, column),
                        ),
                      ),
                      onDefaultFormatChanged: (id) => unawaited(
                        _attempt(context, () => cubit.defaultFormatChanged(id)),
                      ),
                    ),
                    if (plan != null) ...[
                      TitleImportPreview(plan: plan),
                      if (plan.issues.isNotEmpty)
                        TitleImportIssues(issues: plan.issues),
                    ],
                  ],
          ),
        );
      },
    );
  }
}
