import 'dart:io';
import 'dart:ui';

import 'package:docuscan/core/services/app_paths.dart';
import 'package:docuscan/features/documents/data/document_repository.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/editor/data/image_processor.dart';
import 'package:docuscan/features/folders/data/default_folders.dart';
import 'package:docuscan/features/ocr/data/ocr_service.dart';
import 'package:docuscan/features/ocr/domain/ocr_result.dart';
import 'package:docuscan/features/pdf/data/pdf_service.dart';
import 'package:docuscan/features/scanner/domain/scan_session.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

class SaveProgress {
  const SaveProgress(this.label, this.value);
  final String label;
  final double value;
}

class DocumentPipeline {
  DocumentPipeline({
    required this.repository,
    required this.paths,
    required this.processor,
    required this.ocr,
    required this.pdf,
  });

  final DocumentRepository repository;
  final AppPaths paths;
  final ImageProcessor processor;
  final OcrService ocr;
  final PdfService pdf;

  Future<ScanDocument> saveSession({
    required ScanSession session,
    required AppSettings settings,
    void Function(SaveProgress progress)? onProgress,
  }) async {
    if (session.pages.isEmpty) {
      throw StateError('The session has no pages to save.');
    }
    final id = session.documentId ?? repository.newId();
    final pageDir = Directory(p.join(paths.scans.path, id));
    await pageDir.create(recursive: true);
    onProgress?.call(const SaveProgress('Preparing pages', 0.05));

    final pagePaths = <String>[];
    final pdfPages = <PdfPageInput>[];
    final ocrParts = <String>[];
    final quality = jpegQualityFor(settings.pdfQuality);

    for (var index = 0; index < session.pages.length; index++) {
      final page = session.pages[index];
      onProgress?.call(
        SaveProgress(
          'Enhancing page ${index + 1} of ${session.pages.length}',
          0.08 + (index / session.pages.length) * 0.45,
        ),
      );
      final sourceBytes = await File(page.displayPath).readAsBytes();
      final processed = page.edits.isIdentity
          ? await processor.encodeJpeg(sourceBytes, quality: quality)
          : await processor.applyEdits(
              bytes: sourceBytes,
              edits: page.edits,
              quality: quality,
            );
      final pagePath = p.join(pageDir.path, 'page_${index + 1}.jpg');
      await File(pagePath).writeAsBytes(processed, flush: true);
      pagePaths.add(pagePath);

      PageOcrResult? ocrResult;
      if (settings.autoOcr) {
        onProgress?.call(
          SaveProgress(
            'Reading text on page ${index + 1}',
            0.55 + (index / session.pages.length) * 0.2,
          ),
        );
        try {
          ocrResult = await ocr.recognizeFile(
            pagePath,
            language: settings.ocrLanguage,
          );
          if (ocrResult.text.trim().isNotEmpty) {
            ocrParts.add('— Page ${index + 1} —\n${ocrResult.text.trim()}');
          }
        } catch (_) {
          ocrResult = null;
        }
      }

      final decoded = img.decodeImage(processed);
      pdfPages.add(
        PdfPageInput(
          imageBytes: processed,
          ocr: ocrResult,
          pixelSize: decoded == null
              ? null
              : Size(decoded.width.toDouble(), decoded.height.toDouble()),
        ),
      );
    }

    onProgress?.call(const SaveProgress('Creating PDF', 0.82));
    final pdfBytes = await pdf.build(
      pages: pdfPages,
      pageSize: settings.pageSize,
      quality: settings.pdfQuality,
    );
    final pdfPath = p.join(paths.pdfs.path, '$id.pdf');
    await pdf.writeFile(pdfBytes, pdfPath);

    onProgress?.call(const SaveProgress('Saving thumbnail', 0.92));
    final thumbBytes = await processor.thumbnail(
      await File(pagePaths.first).readAsBytes(),
    );
    final thumbPath = p.join(paths.thumbnails.path, '$id.jpg');
    await File(thumbPath).writeAsBytes(thumbBytes, flush: true);

    final now = DateTime.now();
    final name =
        session.existingName ??
        (settings.autoNameDocuments
            ? 'Scan ${DateFormat('yyyy-MM-dd HH:mm').format(now)}'
            : 'Untitled scan');

    final document = ScanDocument(
      id: id,
      name: name,
      createdAt: session.existingCreatedAt ?? now,
      modifiedAt: now,
      pageCount: pagePaths.length,
      folderId: session.folderId ?? DefaultFolders.other.id,
      source: session.source,
      thumbnailPath: thumbPath,
      localFilePath: pageDir.path,
      pdfPath: pdfPath,
      ocrContent: ocrParts.join('\n\n'),
      isFavorite: session.isFavorite,
      tags: session.tags,
      pagePaths: pagePaths,
    );
    await repository.upsertDocument(document);
    onProgress?.call(const SaveProgress('Done', 1));
    return document;
  }

  Future<ScanDocument> importPdf({
    required String pdfPath,
    required AppSettings settings,
  }) async {
    final id = repository.newId();
    final stored = p.join(paths.pdfs.path, '$id.pdf');
    await File(pdfPath).copy(stored);
    final now = DateTime.now();
    final name = settings.autoNameDocuments
        ? 'PDF ${DateFormat('yyyy-MM-dd HH:mm').format(now)}'
        : p.basenameWithoutExtension(pdfPath);
    final document = ScanDocument(
      id: id,
      name: name,
      createdAt: now,
      modifiedAt: now,
      pageCount: 1,
      folderId: DefaultFolders.other.id,
      source: DocumentSource.importedPdf,
      pdfPath: stored,
      localFilePath: stored,
    );
    await repository.upsertDocument(document);
    return document;
  }

  Future<ScanDocument> duplicate(ScanDocument source) async {
    final id = repository.newId();
    final pageDir = Directory(p.join(paths.scans.path, id));
    await pageDir.create(recursive: true);
    final pages = <String>[];
    for (var index = 0; index < source.pagePaths.length; index++) {
      final origin = source.pagePaths[index];
      if (!File(origin).existsSync()) continue;
      final target = p.join(
        pageDir.path,
        'page_${index + 1}${p.extension(origin)}',
      );
      await File(origin).copy(target);
      pages.add(target);
    }
    String? thumb;
    if (source.thumbnailPath != null &&
        File(source.thumbnailPath!).existsSync()) {
      thumb = p.join(paths.thumbnails.path, '$id.jpg');
      await File(source.thumbnailPath!).copy(thumb);
    }
    String? pdf;
    if (source.pdfPath != null && File(source.pdfPath!).existsSync()) {
      pdf = p.join(paths.pdfs.path, '$id.pdf');
      await File(source.pdfPath!).copy(pdf);
    }
    final now = DateTime.now();
    final copy = ScanDocument(
      id: id,
      name: '${source.name} copy',
      createdAt: now,
      modifiedAt: now,
      pageCount: pages.isEmpty ? source.pageCount : pages.length,
      folderId: source.folderId,
      source: source.source,
      thumbnailPath: thumb,
      localFilePath: pages.isEmpty ? source.localFilePath : pageDir.path,
      pdfPath: pdf,
      ocrContent: source.ocrContent,
      tags: source.tags,
      pagePaths: pages,
    );
    await repository.upsertDocument(copy);
    return copy;
  }

  Future<String> exportText(ScanDocument document) async {
    final file = File(
      p.join(paths.temporary.path, '${document.name.replaceAll(' ', '_')}.txt'),
    );
    await file.writeAsString(
      document.ocrContent.isEmpty ? document.name : document.ocrContent,
    );
    return file.path;
  }
}

final imageProcessorProvider = Provider<ImageProcessor>(
  (ref) => ImageProcessor(),
);

final documentPipelineProvider = Provider<DocumentPipeline>((ref) {
  return DocumentPipeline(
    repository: ref.watch(documentRepositoryProvider),
    paths: ref.watch(appPathsProvider),
    processor: ref.watch(imageProcessorProvider),
    ocr: ref.watch(ocrServiceProvider),
    pdf: ref.watch(pdfServiceProvider),
  );
});
