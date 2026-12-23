// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: AGPL-3.0-only

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:injectable/injectable.dart';
import 'package:khulla/core/error/app_exception.dart';
import 'package:khulla/core/logging/app_logger.dart';
import 'package:khulla/features/circulation/loan/domain/models/loan_slip.dart';
import 'package:khulla/features/settings/domain/library_settings_repository.dart';
import 'package:khulla/features/settings/domain/models/library_profile.dart';
import 'package:khulla_ui/khulla_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Lays a [LoanSlip] out for whatever paper the operator picks and hands it
/// to the operating system.
///
/// On a receipt roll the page is exactly as long as the slip, so the printer
/// does not feed blank paper. On a sheet the slip sits in the top corner.
///
/// Text is drawn by Flutter and placed as images: the PDF library does not
/// shape Devanagari, and a slip that garbles a Nepali title is no use.
@lazySingleton
class LoanSlipPrinter {
  LoanSlipPrinter(this._settings);

  final LibrarySettingsRepository _settings;

  static const double _mm = PdfPageFormat.mm;

  /// Paper up to this wide is a receipt roll; anything wider is a sheet.
  static const double _rollMaxWidth = 90 * _mm;
  static const double _slipMaxWidth = 74 * _mm;
  static const double _gap = 2 * _mm;

  /// Twice a thermal head's 203 dpi, so strokes stay crisp once scaled down.
  static const double _pixelsPerPoint = 406 / PdfPageFormat.inch;

  /// Returns whether the slip reached the printer. A dismissed dialog is not
  /// an error, so it answers `false` rather than throwing.
  Future<bool> printSlip(LoanSlip slip) async {
    final profile = await _settings.findProfile();
    try {
      return await Printing.layoutPdf(
        name: 'khulla-loan-slip',
        // A browser prints the page it is given; everywhere else the chosen
        // printer reports its own paper.
        format: kIsWeb ? PdfPageFormat.roll80 : PdfPageFormat.standard,
        // Windows: keep the driver's paper instead of forcing A4 on a roll.
        usePrinterSettings: true,
        onLayout: (format) =>
            buildSlip(slip: slip, format: format, profile: profile),
      );
    } on Object catch (error, stackTrace) {
      AppLogger.warn(
        'Loan slip did not print',
        source: 'LoanSlipPrinter.printSlip',
        error: error,
        stackTrace: stackTrace,
      );
      throw const StorageException.because(AppErrorReason.loanSlipPrintFailed);
    }
  }

  @visibleForTesting
  Future<Uint8List> buildSlip({
    required LoanSlip slip,
    required PdfPageFormat format,
    LibraryProfile? profile,
  }) async {
    final isRoll = format.width <= _rollMaxWidth;
    final minMargin = (isRoll ? 3 : 10) * _mm;
    final margin = pw.EdgeInsets.fromLTRB(
      math.max(format.marginLeft, minMargin),
      math.max(format.marginTop, minMargin),
      math.max(format.marginRight, minMargin),
      math.max(format.marginBottom, minMargin),
    );
    final width = math.min(format.width - margin.horizontal, _slipMaxWidth);

    final blocks = <pw.Widget>[];
    var height = 0.0;

    Future<void> text(
      String value, {
      double size = 9,
      bool bold = false,
      bool centered = false,
    }) async {
      if (value.trim().isEmpty) return;
      final line = await _drawText(
        value.trim(),
        width: width,
        size: size,
        bold: bold,
        centered: centered,
      );
      blocks.add(line.widget);
      height += line.height;
    }

    void gap() {
      blocks.add(pw.SizedBox(height: _gap));
      height += _gap;
    }

    void rule() {
      gap();
      blocks.add(
        pw.Container(width: width, height: 0.75, color: PdfColors.black),
      );
      height += 0.75;
      gap();
    }

    await text(profile?.name ?? '', size: 12, bold: true, centered: true);
    await text(profile?.address ?? '', size: 8, centered: true);
    await text(profile?.phone ?? '', size: 8, centered: true);
    if (blocks.isNotEmpty) rule();

    await text(slip.heading, size: 10, bold: true);
    for (final detail in slip.details) {
      await text(detail);
    }
    rule();
    for (final (index, book) in slip.books.indexed) {
      if (index > 0) gap();
      await text('${index + 1}. ${book.title}', bold: true);
      await text(book.detail);
    }
    rule();
    for (final line in slip.footer) {
      await text(line);
    }

    // The extra point keeps rounding from pushing the last line off the page.
    final slipHeight = height + margin.vertical + 1;
    final doc = pw.Document();
    if (isRoll && slipHeight <= format.height) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(format.width, slipHeight),
          // A short slip is wider than it is long; it is still portrait.
          orientation: pw.PageOrientation.natural,
          margin: margin,
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: blocks,
          ),
        ),
      );
    } else {
      doc.addPage(
        pw.MultiPage(
          pageFormat: format,
          margin: margin,
          maxPages: 100,
          build: (_) => blocks,
        ),
      );
    }
    return await doc.save();
  }

  Future<({pw.Widget widget, double height})> _drawText(
    String value, {
    required double width,
    required double size,
    required bool bold,
    required bool centered,
  }) async {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: AppFonts.poppins,
          fontSize: size,
          // Room for the marks above and below a Devanagari line.
          height: 1.55,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: Colors.black,
        ),
      ),
      textAlign: centered ? TextAlign.center : TextAlign.start,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: width, maxWidth: width);
    final height = painter.height;
    final pixelWidth = (width * _pixelsPerPoint).ceil();
    final pixelHeight = (height * _pixelsPerPoint).ceil();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(Colors.white, BlendMode.src)
      ..scale(_pixelsPerPoint);
    painter
      ..paint(canvas, Offset.zero)
      ..dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(pixelWidth, pixelHeight);
    picture.dispose();
    final data = await image.toByteData();
    image.dispose();

    return (
      widget: pw.Image(
        pw.RawImage(
          bytes: data!.buffer.asUint8List(),
          width: pixelWidth,
          height: pixelHeight,
        ),
        width: width,
        height: height,
        fit: pw.BoxFit.fill,
      ),
      height: height,
    );
  }
}
