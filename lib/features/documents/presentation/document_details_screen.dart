import 'dart:io';

import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/extensions/date_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/core/widgets/app_page.dart';
import 'package:docuscan/core/widgets/document_tile.dart';
import 'package:docuscan/features/documents/data/document_pipeline.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:docuscan/features/scanner/presentation/scan_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';

class DocumentDetailsScreen extends ConsumerWidget {
  const DocumentDetailsScreen({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(documentLibraryProvider);
    final document = ref
        .watch(documentLibraryProvider.notifier)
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
    final thumb = document.thumbnailPath;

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
              onTap: document.hasPdf
                  ? () => context.push('/documents/${document.id}/pdf')
                  : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: thumb != null && File(thumb).existsSync()
                      ? Image.file(File(thumb), fit: BoxFit.cover)
                      : ColoredBox(
                          color: context.colors.primaryContainer.withValues(
                            alpha: 0.5,
                          ),
                          child: const Center(child: DocumentThumb(size: 56)),
                        ),
                ),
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
            if (document.hasPdf)
              FilledButton.icon(
                onPressed: () => context.push('/documents/${document.id}/pdf'),
                icon: Icon(PhosphorIconsRegular.filePdf, size: 18),
                label: const Text('Preview PDF'),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.push('/documents/${document.id}/text'),
              icon: Icon(PhosphorIconsRegular.textT, size: 18),
              label: const Text('View text'),
            ),
            const SizedBox(height: 10),
            if (document.hasPdf)
              OutlinedButton.icon(
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(document.pdfPath!)],
                    text: document.name,
                  ),
                ),
                icon: Icon(PhosphorIconsRegular.shareNetwork, size: 18),
                label: const Text('Share PDF'),
              ),
            const SizedBox(height: 10),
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
                  await ref
                      .read(documentLibraryProvider.notifier)
                      .rename(document.id, name);
                }
              },
              icon: Icon(PhosphorIconsRegular.pencilSimple, size: 18),
              label: const Text('Rename'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () =>
                  _move(context, ref, document.id, library.folders),
              icon: Icon(PhosphorIconsRegular.folderSimple, size: 18),
              label: const Text('Move to folder'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _tags(context, ref, document.id, document.tags),
              icon: Icon(PhosphorIconsRegular.tag, size: 18),
              label: const Text('Tags'),
            ),
            const SizedBox(height: 10),
            if (document.pagePaths.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(scanSessionProvider.notifier).loadExisting(document);
                  context.push('/scan/review');
                },
                icon: Icon(PhosphorIconsRegular.pencilLine, size: 18),
                label: const Text('Edit pages'),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final copy = await ref
                    .read(documentPipelineProvider)
                    .duplicate(document);
                await ref.read(documentLibraryProvider.notifier).upsert(copy);
                if (context.mounted) {
                  context.showToast('Duplicate saved');
                }
              },
              icon: Icon(PhosphorIconsRegular.copy, size: 18),
              label: const Text('Duplicate'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Delete document?'),
                      content: const Text(
                        'The PDF, images, and recognized text will be removed from this device.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    );
                  },
                );
                if (confirmed == true) {
                  await ref
                      .read(documentLibraryProvider.notifier)
                      .delete(document.id);
                  if (context.mounted) context.pop();
                }
              },
              icon: Icon(PhosphorIconsRegular.trash, size: 18),
              label: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    String id,
    List<DocumentFolder> folders,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final folder in folders)
                ListTile(
                  title: Text(folder.name),
                  onTap: () => Navigator.pop(context, folder.id),
                ),
            ],
          ),
        );
      },
    );
    if (selected != null) {
      await ref
          .read(documentLibraryProvider.notifier)
          .moveToFolder(id, selected);
    }
  }

  Future<void> _tags(
    BuildContext context,
    WidgetRef ref,
    String id,
    List<String> current,
  ) async {
    final controller = TextEditingController(text: current.join(', '));
    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tags'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'work, invoice, 2026'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (value == null) return;
    final tags = value
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
    await ref.read(documentLibraryProvider.notifier).setTags(id, tags);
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
