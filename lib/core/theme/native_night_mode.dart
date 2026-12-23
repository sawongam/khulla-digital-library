// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mirrors the in-app [ThemeMode] to Android so the native splash, drawn before
/// Flutter starts, matches it rather than the phone's system theme. Takes
/// effect on Android 12+ only; a no-op elsewhere.
abstract final class NativeNightMode {
  static const _channel = MethodChannel('app.native/night_mode');

  static Future<void> apply(ThemeMode mode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setNightMode', {'mode': mode.name});
    } on Object {
      // Cosmetic only: a failure must never block changing the theme.
    }
  }
}
