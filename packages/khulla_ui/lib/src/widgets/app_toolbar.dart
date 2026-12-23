// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: MIT

import 'package:khulla_ui/khulla_ui.dart';

/// {@template app_toolbar}
/// The row above a collection: a search field that takes the room, filters
/// beside it, and actions on the trailing edge.
///
/// It wraps rather than overflowing. On a phone the search field takes the
/// full width and the filter and action rows fall below it, which is the only
/// arrangement that keeps a four-control toolbar usable at 360px.
/// {@endtemplate}
class AppToolbar extends StatelessWidget {
  /// {@macro app_toolbar}
  const AppToolbar({
    this.search,
    this.filters = const [],
    this.actions = const [],
    this.searchWidth = 360,
    super.key,
  });

  /// The search field, given the flexible width.
  final Widget? search;

  /// Filter controls - chips, a segmented control, a dropdown.
  final List<Widget> filters;

  /// Actions on the trailing edge, primary last.
  final List<Widget> actions;

  /// Preferred search width on a wide toolbar. It still shrinks to fit.
  final double searchWidth;

  /// Room allowed for one text action, its gap included.
  static const double _actionWidth = 120;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;
    final searchField = search;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Every action takes its room before the filters do, so each one moves
        // the point where the filters need a row of their own.
        final stacked =
            constraints.maxWidth <
            searchWidth + 240 + actions.length * _actionWidth;

        // A phone has seven chips and no room to wrap them: three rows of
        // filters would push the first record below the fold. They sit in one
        // row that scrolls sideways, with the last chip allowed to peek past
        // the page margin so it reads as scrollable.
        final scrolling = stacked && context.formFactor.isCompact;

        final filterRow = scrolling
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final (index, filter) in filters.indexed) ...[
                      if (index > 0) SizedBox(width: spacing.xs),
                      filter,
                    ],
                  ],
                ),
              )
            : Wrap(
                spacing: spacing.xs,
                runSpacing: spacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: filters,
              );
        final actionRow = Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        );

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (searchField != null) ...[
                searchField,
                SizedBox(height: spacing.sm),
              ],
              if (filters.isNotEmpty) ...[
                filterRow,
                SizedBox(height: spacing.sm),
              ],
              if (actions.isNotEmpty)
                Align(alignment: Alignment.centerLeft, child: actionRow),
            ],
          );
        }

        return Row(
          children: [
            if (searchField != null) ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: searchWidth),
                child: searchField,
              ),
              SizedBox(width: spacing.sm),
            ],
            Expanded(child: filterRow),
            if (actions.isNotEmpty) ...[SizedBox(width: spacing.sm), actionRow],
          ],
        );
      },
    );
  }
}
