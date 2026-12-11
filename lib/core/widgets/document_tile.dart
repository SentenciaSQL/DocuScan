import 'dart:io';

import 'package:docuscan/app/theme/app_radii.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/extensions/date_ext.dart';
import 'package:docuscan/core/widgets/app_card.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class DocumentGridCard extends StatelessWidget {
  const DocumentGridCard({
    super.key,
    required this.document,
    required this.folderName,
    this.onTap,
  });

  final ScanDocument document;
  final String folderName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.lg),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: context.colors.primaryContainer.withValues(
                      alpha: 0.55,
                    ),
                    child: DocumentThumb(path: document.thumbnailPath),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _Badge(
                      icon: document.hasPdf
                          ? PhosphorIconsFill.filePdf
                          : PhosphorIconsFill.image,
                      label: document.hasPdf ? 'PDF' : 'Scan',
                    ),
                  ),
                  if (document.isFavorite)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Icon(
                        PhosphorIconsFill.star,
                        size: 16,
                        color: const Color(0xFFD4921A),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'} · ${document.createdAt.calendarLabel}',
                  style: context.texts.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.document,
    required this.folderName,
    this.onTap,
    this.snippet,
  });

  final ScanDocument document;
  final String folderName;
  final VoidCallback? onTap;
  final String? snippet;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadii.tile,
            child: SizedBox(
              width: 56,
              height: 72,
              child: ColoredBox(
                color: context.colors.primaryContainer.withValues(alpha: 0.7),
                child: DocumentThumb(size: 28, path: document.thumbnailPath),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '$folderName · ${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'}',
                  style: context.texts.bodySmall,
                ),
                if (snippet != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    snippet!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                document.createdAt.relativeLabel,
                style: context.texts.bodySmall,
              ),
              if (document.hasPdf) ...[
                const SizedBox(height: 8),
                Icon(
                  PhosphorIconsFill.filePdf,
                  size: 16,
                  color: context.colors.primary,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class DocumentThumb extends StatelessWidget {
  const DocumentThumb({super.key, this.size = 36, this.path});

  final double size;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final filePath = path;
    if (filePath != null && File(filePath).existsSync()) {
      return Image.file(
        File(filePath),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    return Center(
      child: Icon(
        PhosphorIconsRegular.scan,
        size: size,
        color: context.colors.primary,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.surface.withValues(alpha: 0.92),
        borderRadius: AppRadii.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: context.colors.primary),
          const SizedBox(width: 4),
          Text(label, style: context.texts.labelMedium),
        ],
      ),
    );
  }
}
