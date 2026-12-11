import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:docuscan/core/errors/failures.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/features/documents/data/document_pipeline.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/scanner/data/capture_service.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> captureAndOpenReview(
  BuildContext context,
  WidgetRef ref, {
  ScannerSource source = ScannerSource.cameraAndGallery,
}) async {
  final capture = ref.read(captureServiceProvider);
  try {
    final paths = await capture.scanDocuments(source: source);
    if (!context.mounted || paths.isEmpty) return;
    final filter = ref.read(settingsControllerProvider).imageFilter;
    ref.read(scanSessionProvider.notifier).startNew();
    ref
        .read(scanSessionProvider.notifier)
        .addImagePaths(paths, defaultFilter: filter);
    if (context.mounted) context.push('/scan/review');
  } on AppFailure catch (error) {
    if (context.mounted) context.showToast(error.message);
  } catch (_) {
    if (context.mounted) {
      context.showToast('Scanning was cancelled or could not start.');
    }
  }
}

Future<void> importImagesAndOpenReview(
  BuildContext context,
  WidgetRef ref,
) async {
  try {
    final paths = await ref.read(captureServiceProvider).pickGalleryImages();
    if (!context.mounted || paths.isEmpty) return;
    final session = ref.read(scanSessionProvider);
    if (session.isEmpty) {
      ref
          .read(scanSessionProvider.notifier)
          .startNew(source: DocumentSource.importedImage);
    }
    ref
        .read(scanSessionProvider.notifier)
        .addImagePaths(
          paths,
          source: session.isEmpty ? DocumentSource.importedImage : null,
          defaultFilter: ref.read(settingsControllerProvider).imageFilter,
        );
    if (context.mounted) context.push('/scan/review');
  } on AppFailure catch (error) {
    if (context.mounted) context.showToast(error.message);
  }
}

Future<void> importFilesAndOpenReview(
  BuildContext context,
  WidgetRef ref,
) async {
  try {
    final paths = await ref.read(captureServiceProvider).pickImagesFromFiles();
    if (!context.mounted || paths.isEmpty) return;
    ref
        .read(scanSessionProvider.notifier)
        .startNew(source: DocumentSource.importedImage);
    ref
        .read(scanSessionProvider.notifier)
        .addImagePaths(paths, source: DocumentSource.importedImage);
    if (context.mounted) context.push('/scan/review');
  } on AppFailure catch (error) {
    if (context.mounted) context.showToast(error.message);
  } catch (_) {
    if (context.mounted) context.showToast('That file type is not supported.');
  }
}

Future<void> openManualCamera(BuildContext context, WidgetRef ref) async {
  if (ref.read(scanSessionProvider).isEmpty) {
    ref.read(scanSessionProvider.notifier).startNew();
  }
  if (context.mounted) context.push('/scan/camera');
}

Future<void> importPdfToLibrary(BuildContext context, WidgetRef ref) async {
  try {
    final path = await ref.read(captureServiceProvider).pickPdf();
    if (!context.mounted || path == null) return;
    final document = await ref
        .read(documentPipelineProvider)
        .importPdf(
          pdfPath: path,
          settings: ref.read(settingsControllerProvider),
        );
    await ref.read(documentLibraryProvider.notifier).upsert(document);
    if (context.mounted) {
      context.showToast('PDF imported');
      context.push('/documents/${document.id}');
    }
  } on AppFailure catch (error) {
    if (context.mounted) context.showToast(error.message);
  } catch (_) {
    if (context.mounted) context.showToast('The PDF could not be imported.');
  }
}
