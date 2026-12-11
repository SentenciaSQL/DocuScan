import 'dart:io';

import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class PdfPreviewScreen extends ConsumerWidget {
  const PdfPreviewScreen({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final document = ref
        .watch(documentLibraryProvider.notifier)
        .byId(documentId);
    final path = document?.pdfPath;
    if (document == null || path == null || !File(path).existsSync()) {
      return Scaffold(
        appBar: AppBar(title: const Text('PDF')),
        body: const Center(child: Text('No PDF is available yet.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(document.name),
        actions: [
          IconButton(
            onPressed: () => SharePlus.instance.share(
              ShareParams(files: [XFile(path)], text: document.name),
            ),
            icon: Icon(PhosphorIconsRegular.shareNetwork),
          ),
        ],
      ),
      body: PdfPreview(
        build: (_) => File(path).readAsBytes(),
        canChangePageFormat: false,
        canChangeOrientation: false,
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
