// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:khulla/features/catalog/title_import/domain/models/title_import_plan.dart';
import 'package:khulla/features/catalog/title_import/domain/title_import_rules.dart';

/// Drift access for a bulk import: the facts it is judged on, and its write.
abstract interface class TitleImportLocalDataSource {
  Future<TitleImportCatalogue> findCatalogue();

  /// Runs [plan] on the catalogue as it stands inside the transaction, then
  /// writes the outcome in that same transaction.
  Future<TitleImportResult> insertPlanned(
    TitleImportPlan Function(TitleImportCatalogue catalogue) plan,
  );
}
