// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/core/feedback/app_toast_tone.dart';
import 'package:khulla_ui/khulla_ui.dart';
import 'package:toastification/toastification.dart';

/// Transient feedback floated at the bottom of the window. Needs an
/// `AppToastWrapper` above the app.
///
/// Capped in width, so it reads the same in a maximised desktop window as it
/// does on a phone.
abstract final class AppToast {
  /// How long a toast stays up when the caller does not say.
  static const defaultDuration = Duration(milliseconds: 2200);

  /// A neutral notice.
  static void info(
    BuildContext context, {
    required String message,
    String? description,
    Duration? duration,
  }) => _show(
    context,
    tone: AppToastTone.info,
    message: message,
    description: description,
    duration: duration,
  );

  /// A success the screen has no other way to show.
  static void success(
    BuildContext context, {
    required String message,
    String? description,
    Duration? duration,
  }) => _show(
    context,
    tone: AppToastTone.success,
    message: message,
    description: description,
    duration: duration,
  );

  /// A partial success, or something that needs attention soon.
  static void warning(
    BuildContext context, {
    required String message,
    String? description,
    Duration? duration,
  }) => _show(
    context,
    tone: AppToastTone.warning,
    message: message,
    description: description,
    duration: duration,
  );

  /// A failed write.
  static void error(
    BuildContext context, {
    required String message,
    String? description,
    Duration? duration,
  }) => _show(
    context,
    tone: AppToastTone.error,
    message: message,
    description: description,
    duration: duration,
  );

  static void _show(
    BuildContext context, {
    required AppToastTone tone,
    required String message,
    required String? description,
    required Duration? duration,
  }) {
    final spacing = context.appSpacing;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    toastification.showCustom(
      context: context,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: duration ?? defaultDuration,
      animationDuration: context.appMotion.layout,
      builder: (context, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            0,
            spacing.md,
            spacing.sm + bottomInset,
          ),
          child: _AppToastCard(
            tone: tone,
            message: message,
            description: description,
          ),
        ),
      ),
    );
  }
}

/// A round badge in the tone's colour, then the message and an optional
/// description. The card is only as wide as its words.
class _AppToastCard extends StatelessWidget {
  const _AppToastCard({
    required this.tone,
    required this.message,
    this.description,
  });

  final AppToastTone tone;
  final String message;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final metrics = context.appMetrics;
    final textTheme = context.textTheme;
    final radius = BorderRadius.circular(context.appRadius.container);
    final status = switch (tone) {
      AppToastTone.success => AppStatusTone.success,
      AppToastTone.warning => AppStatusTone.warning,
      AppToastTone.error => AppStatusTone.danger,
      AppToastTone.info => AppStatusTone.info,
    };
    final hue = status.foreground(context);

    return DecoratedBox(
      // A toast floats over the page, so it takes the overlay depth - the
      // same one a dialog and a side sheet use.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: context.appShadows.overlay,
      ),
      child: Material(
        // A soft grey card on white; a step above the canvas in dark.
        color: colors.secondary,
        borderRadius: radius,
        child: Padding(
          // Equal inset on the leading, top and bottom edges keeps the badge
          // evenly spaced from the corner.
          padding: EdgeInsetsDirectional.fromSTEB(
            spacing.xs,
            spacing.xs,
            spacing.md,
            spacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hue.withValues(alpha: 0.12),
                ),
                child: SizedBox.square(
                  dimension: metrics.iconLarge + spacing.xs,
                  child: Center(
                    child: switch (tone) {
                      AppToastTone.success => AppCheckmark(
                        size: metrics.icon,
                        color: hue,
                      ),
                      AppToastTone.warning => AppIcon(
                        AppIcons.toastWarning,
                        size: metrics.icon,
                        color: hue,
                      ),
                      AppToastTone.error => AppIcon(
                        AppIcons.toastError,
                        size: metrics.icon,
                        color: hue,
                      ),
                      AppToastTone.info => AppIcon(
                        AppIcons.toastInfo,
                        size: metrics.icon,
                        color: hue,
                      ),
                    },
                  ),
                ),
              ),
              SizedBox(width: spacing.xs),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textHigh,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                    if (description case final line?)
                      Text(
                        line,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
