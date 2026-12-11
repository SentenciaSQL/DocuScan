import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/features/documents/data/document_pipeline.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/ocr/data/ocr_service.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';

class OcrTextScreen extends ConsumerStatefulWidget {
  const OcrTextScreen({super.key, required this.documentId});

  final String documentId;

  @override
  ConsumerState<OcrTextScreen> createState() => _OcrTextScreenState();
}

class _OcrTextScreenState extends ConsumerState<OcrTextScreen> {
  final _query = TextEditingController();
  bool _running = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final document = ref
        .watch(documentLibraryProvider.notifier)
        .byId(widget.documentId);
    if (document == null) {
      return const Scaffold(body: Center(child: Text('Document not found')));
    }
    final needle = _query.text.trim().toLowerCase();
    final text = document.ocrContent;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recognized text'),
        actions: [
          IconButton(
            tooltip: 'Copy',
            onPressed: text.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) context.showToast('Copied');
                  },
            icon: Icon(PhosphorIconsRegular.copy),
          ),
          IconButton(
            tooltip: 'Export TXT',
            onPressed: text.isEmpty
                ? null
                : () async {
                    final path = await ref
                        .read(documentPipelineProvider)
                        .exportText(document);
                    await SharePlus.instance.share(
                      ShareParams(files: [XFile(path)]),
                    );
                  },
            icon: Icon(PhosphorIconsRegular.export),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _query,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Find in text',
                prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass),
              ),
            ),
          ),
          if (text.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'No text yet. Run recognition on the saved pages. It stays on this device.',
                    style: context.texts.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _running || document.pagePaths.isEmpty
                        ? null
                        : () => _runOcr(document.id),
                    child: Text(_running ? 'Reading…' : 'Recognize text'),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: SelectableText(
                  text,
                  style: context.texts.bodyLarge?.copyWith(
                    backgroundColor:
                        needle.isEmpty || !text.toLowerCase().contains(needle)
                        ? null
                        : context.colors.primaryContainer,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _runOcr(String id) async {
    final document = ref.read(documentLibraryProvider.notifier).byId(id);
    if (document == null) return;
    setState(() => _running = true);
    final ocr = ref.read(ocrServiceProvider);
    final language = ref.read(settingsControllerProvider).ocrLanguage;
    final parts = <String>[];
    try {
      for (var i = 0; i < document.pagePaths.length; i++) {
        final result = await ocr.recognizeFile(
          document.pagePaths[i],
          language: language,
        );
        if (result.text.trim().isNotEmpty) {
          parts.add('— Page ${i + 1} —\n${result.text.trim()}');
        }
      }
      await ref
          .read(documentLibraryProvider.notifier)
          .updateOcr(document.id, parts.join('\n\n'));
    } catch (_) {
      if (mounted) context.showToast('Text recognition failed on this device.');
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }
}
