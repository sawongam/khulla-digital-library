// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/l10n/l10n.dart';
import 'package:khulla_ui/khulla_ui.dart';

/// How to lay the book list out, before a file is chosen.
class TitleImportIntro extends StatelessWidget {
  const TitleImportIntro({required this.onSaveTemplate, super.key});

  final VoidCallback onSaveTemplate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.appSpacing;
    final tips = [
      l10n.titleImportTipHeadings,
      l10n.titleImportTipTitle,
      l10n.titleImportTipCopies,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, tip) in tips.indexed) ...[
          if (index > 0) SizedBox(height: spacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                AppIcons.check,
                size: spacing.lg - 2,
                color: context.appColors.textMuted,
              ),
              SizedBox(width: spacing.sm),
              Expanded(child: Text(tip, style: context.textTheme.bodyMedium)),
            ],
          ),
        ],
        SizedBox(height: spacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            onPressed: onSaveTemplate,
            child: Text(l10n.titleImportTemplate),
          ),
        ),
      ],
    );
  }
}
