import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:docuscan/core/errors/failures.dart';
import 'package:docuscan/features/ocr/domain/ocr_result.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfPageInput {
  const PdfPageInput({required this.imageBytes, this.ocr, this.pixelSize});

  final Uint8List imageBytes;
  final PageOcrResult? ocr;
  final Size? pixelSize;
}

class PdfService {
  Future<Uint8List> build({
    required List<PdfPageInput> pages,
    required PageSizePreset pageSize,
    required PdfQuality quality,
  }) async {
    if (pages.isEmpty) {
      throw const PdfFailure('A PDF needs at least one page.');
    }
    try {
      final document = pw.Document();
      for (final page in pages) {
        final image = pw.MemoryImage(page.imageBytes);
        final format = _formatFor(pageSize, page.pixelSize);
        document.addPage(
          pw.Page(
            pageFormat: format,
            margin: pw.EdgeInsets.zero,
            build: (context) {
              return pw.Stack(
                children: [
                  pw.SizedBox.expand(
                    child: pw.Image(image, fit: pw.BoxFit.contain),
                  ),
                  if (page.ocr != null && page.pixelSize != null)
                    ..._searchableLayer(page.ocr!, page.pixelSize!, format),
                ],
              );
            },
          ),
        );
      }
      return await document.save();
    } catch (error) {
      throw const PdfFailure('The PDF could not be created.');
    }
  }

  Future<void> writeFile(Uint8List bytes, String path) {
    return File(path).writeAsBytes(bytes, flush: true);
  }

  PdfPageFormat _formatFor(PageSizePreset preset, Size? pixelSize) {
    return switch (preset) {
      PageSizePreset.a4 => PdfPageFormat.a4,
      PageSizePreset.letter => PdfPageFormat.letter,
      PageSizePreset.legal => PdfPageFormat.legal,
      PageSizePreset.original =>
        pixelSize == null
            ? PdfPageFormat.a4
            : PdfPageFormat(pixelSize.width * 0.75, pixelSize.height * 0.75),
    };
  }

  List<pw.Widget> _searchableLayer(
    PageOcrResult ocr,
    Size pixelSize,
    PdfPageFormat format,
  ) {
    if (pixelSize.width == 0 || pixelSize.height == 0) return const [];
    final scaleX = format.width / pixelSize.width;
    final scaleY = format.height / pixelSize.height;
    return [
      for (final block in ocr.blocks)
        if (block.text.trim().isNotEmpty)
          pw.Positioned(
            left: block.left * scaleX,
            top: block.top * scaleY,
            child: pw.SizedBox(
              width: block.width * scaleX,
              height: block.height * scaleY,
              child: pw.Opacity(
                opacity: 0.01,
                child: pw.Text(
                  block.text,
                  style: pw.TextStyle(
                    fontSize: (block.height * scaleY).clamp(6, 22),
                  ),
                ),
              ),
            ),
          ),
    ];
  }
}

int jpegQualityFor(PdfQuality quality) => switch (quality) {
  PdfQuality.low => 42,
  PdfQuality.medium => 72,
  PdfQuality.high => 92,
};

final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
