import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/extensions/date_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/document_tile.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class DocumentDetailsScreen extends ConsumerWidget {
  const DocumentDetailsScreen({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(documentLibraryProvider);
    final document = ref
        .read(documentLibraryProvider.notifier)
        .byId(documentId);

    if (document == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('This document is no longer in the library.'),
        ),
      );
    }

    final folder = library.folderById(document.folderId);

    return Scaffold(
      appBar: AppBar(
        title: Text(document.name),
        actions: [
          IconButton(
            tooltip: document.isFavorite ? 'Remove favorite' : 'Add favorite',
            onPressed: () => ref
                .read(documentLibraryProvider.notifier)
                .toggleFavorite(document.id),
            icon: Icon(
              document.isFavorite
                  ? PhosphorIconsFill.star
                  : PhosphorIconsRegular.star,
            ),
          ),
        ],
      ),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: Container(
                height: 220,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const DocumentThumb(size: 56),
              ),
            ),
            const SizedBox(height: 16),
            Text(document.name, style: context.texts.headlineSmall),
            const SizedBox(height: 6),
            Text(
              '${folder?.name ?? 'Library'} · ${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'}',
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _MetaRow(label: 'Created', value: document.createdAt.calendarLabel),
            _MetaRow(
              label: 'Modified',
              value: document.modifiedAt.calendarLabel,
            ),
            _MetaRow(
              label: 'PDF',
              value: document.hasPdf ? 'Ready' : 'Not generated yet',
            ),
            _MetaRow(
              label: 'OCR',
              value: document.ocrContent.isEmpty
                  ? 'No text yet'
                  : 'Text available',
            ),
            if (document.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final tag in document.tags) Chip(label: Text(tag)),
                ],
              ),
            ],
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                final controller = TextEditingController(text: document.name);
                final name = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Rename document'),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(context, controller.text),
                          child: const Text('Save'),
                        ),
                      ],
                    );
                  },
                );
                if (name != null) {
                  ref
                      .read(documentLibraryProvider.notifier)
                      .rename(document.id, name);
                }
              },
              icon: Icon(PhosphorIconsRegular.pencilSimple, size: 18),
              label: const Text('Rename'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                ref.read(documentLibraryProvider.notifier).delete(document.id);
                context.pop();
              },
              icon: Icon(PhosphorIconsRegular.trash, size: 18),
              label: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: context.texts.bodySmall),
          ),
          Expanded(child: Text(value, style: context.texts.titleSmall)),
        ],
      ),
    );
  }
}
