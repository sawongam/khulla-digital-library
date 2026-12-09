// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: MIT

import 'package:khulla_ui/khulla_ui.dart';

/// {@template app_filter_menu_chip}
/// A toolbar filter that takes one value out of a short list - *more than 3*,
/// *within a year* - rather than being simply on or off.
///
/// Drawn as an [AppFilterChip] so it sits in the same row as the plain
/// toggles. A tap opens the choices below the chip, the current one ticked;
/// while a value is applied the menu ends with [clearLabel], which turns the
/// filter off. The chip's label is [label] at rest and the chosen value's
/// [selectedLabel] once applied, so the row says what it is filtering by
/// without opening anything.
/// {@endtemplate}
class AppFilterMenuChip<T> extends StatelessWidget {
  /// {@macro app_filter_menu_chip}
  const AppFilterMenuChip({
    required this.label,
    required this.options,
    required this.optionLabel,
    required this.selectedLabel,
    required this.value,
    required this.onChanged,
    required this.clearLabel,
    this.icon,
    this.tone = AppStatusTone.brand,
    super.key,
  });

  /// The filter's localized name while nothing is chosen.
  final String label;

  /// The values on offer, in menu order.
  final List<T> options;

  /// How one value reads in the menu.
  final String Function(T value) optionLabel;

  /// How the chip reads once [value] is applied.
  final String Function(T value) selectedLabel;

  /// The applied value, or null when the filter is off.
  final T? value;

  /// Called with the chosen value, or null when the filter is cleared.
  final ValueChanged<T?> onChanged;

  /// The menu's last entry while a value is applied, already localized.
  final String clearLabel;

  /// Optional leading glyph, as on [AppFilterChip].
  final AppIconSpec? icon;

  /// As on [AppFilterChip].
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final current = value;

    // A Builder, so the menu hangs from the chip rather than from whatever
    // widget happens to own this one.
    return Builder(
      builder: (chipContext) => AppFilterChip(
        label: current == null ? label : selectedLabel(current),
        icon: icon,
        tone: tone,
        selected: current != null,
        onSelected: (_) => AppMenuButton.open(chipContext, [
          for (final option in options)
            AppMenuAction(
              label: optionLabel(option),
              icon: option == current ? AppIcons.check : null,
              onSelected: () => onChanged(option),
            ),
          if (current != null)
            AppMenuAction(
              label: clearLabel,
              icon: AppIcons.close,
              onSelected: () => onChanged(null),
            ),
        ]),
      ),
    );
  }
}
