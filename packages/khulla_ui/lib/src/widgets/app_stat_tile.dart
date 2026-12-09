// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: MIT

import 'package:khulla_ui/khulla_ui.dart';

/// One figure on a board: what it counts, the number, and which way it moved.
///
/// The figure is the only loud thing in the tile. The label sits above it in
/// muted body copy and the glyph is drawn bare on the trailing edge, because
/// a tinted square around an icon puts a second surface inside a tile that is
/// already a surface, and a row of four of them reads as decoration competing
/// with the numbers it is supposed to introduce.
///
/// Set [framed] to false to drop the card and let a host draw the surface -
/// that is how [AppStatStrip] turns a row of figures into one instrument
/// panel divided by hairlines rather than four separate floating cards.
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.tone = AppStatusTone.neutral,
    this.trend,
    this.trendValue = 0,
    this.trendInverted = false,
    this.onTap,
    this.isLoading = false,
    this.framed = true,
    super.key,
  });

  /// What the figure counts - *Books borrowed*, *Overdue returns*.
  final String label;

  /// The figure itself, already formatted and localized.
  final String value;

  /// The line under the figure - the period it covers, or what the delta is
  /// measured against.
  final String? caption;

  /// The glyph on the trailing edge of the label row.
  final AppIconSpec? icon;

  /// The tone of the glyph, and of the figure when it is not neutral.
  final AppStatusTone tone;

  /// The delta label, if this figure has a comparison period (`+8.2%`).
  final String? trend;

  /// The delta's sign. Only the sign is read; the text comes from [trend].
  final num trendValue;

  /// Whether a fall is the improvement - overdue, fines, damaged copies.
  final bool trendInverted;

  /// Makes the tile a link to the screen that explains the figure.
  final VoidCallback? onTap;

  /// Renders the figure as a skeleton while the query is in flight.
  final bool isLoading;

  /// Whether the tile draws its own card. False when a host surface - an
  /// [AppStatStrip] - already provides one.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;
    final colors = context.appColors;
    final glyph = icon;
    final captionText = caption;
    final delta = trend;

    // Two tiles share a phone's width, so a label like *Fines outstanding*
    // has no room beside the glyph. On a phone the glyph moves down beside
    // the figure and the label takes the full width, wrapping only when even
    // that is not enough; wider windows keep the layout the tile was drawn
    // for.
    final compact = context.formFactor.isCompact;
    final mark = glyph == null
        ? null
        : AppIcon(
            glyph,
            size: context.appMetrics.icon,
            color: tone.foreground(context),
          );

    final heading = Row(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: compact ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: context.appTextStyles.label.copyWith(
              color: colors.ink500,
            ),
          ),
        ),
        if (mark != null && !compact) ...[SizedBox(width: spacing.xs), mark],
      ],
    );

    final figure = isLoading
        ? const AppSkeleton(width: 96, height: 30)
        : Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.appTextStyles.displaySmall.copyWith(
              color: colors.ink100,
            ),
          );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        heading,
        SizedBox(height: spacing.xs),
        if (compact && mark != null)
          Row(
            children: [
              Expanded(child: figure),
              SizedBox(width: spacing.xs),
              mark,
            ],
          )
        else
          figure,
        if (delta != null || captionText != null) ...[
          SizedBox(height: spacing.xs),
          if (compact)
            // The pill and its caption rarely fit side by side in half a
            // phone; the caption drops under the pill instead of shrinking.
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (delta != null)
                  AppTrendPill(
                    label: delta,
                    value: trendValue,
                    inverted: trendInverted,
                    dense: true,
                  ),
                if (captionText != null)
                  Text(
                    captionText,
                    style: context.appTextStyles.body.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
              ],
            )
          else
            Row(
              children: [
                if (delta != null) ...[
                  AppTrendPill(
                    label: delta,
                    value: trendValue,
                    inverted: trendInverted,
                    dense: true,
                  ),
                  SizedBox(width: spacing.xs),
                ],
                if (captionText != null)
                  Expanded(
                    child: Text(
                      captionText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextStyles.body.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ],
    );

    if (framed) {
      return AppCard(
        onTap: onTap,
        padding: EdgeInsets.all(spacing.md),
        child: body,
      );
    }

    final tap = onTap;
    final padded = Padding(padding: EdgeInsets.all(spacing.md), child: body);
    if (tap == null) return padded;

    return AppRipple(
      onTap: tap,
      pressScale: 1,
      borderRadius: BorderRadius.circular(context.appRadius.container),
      child: padded,
    );
  }
}
