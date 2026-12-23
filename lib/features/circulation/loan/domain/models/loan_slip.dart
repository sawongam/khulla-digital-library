// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

/// One book on a [LoanSlip]: what it is, and when it goes back.
typedef LoanSlipBook = ({String title, String detail});

/// The words on a printed loan slip, already localized and formatted.
///
/// The library's own name and contact lines are not here:
/// the printer reads those from the profile.
class LoanSlip {
  const LoanSlip({
    required this.heading,
    required this.details,
    required this.books,
    required this.footer,
  });

  final String heading;

  /// Who borrowed, on which card, and the date.
  final List<String> details;

  final List<LoanSlipBook> books;

  /// Closing lines under the books.
  final List<String> footer;
}
