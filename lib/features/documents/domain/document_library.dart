import 'package:collection/collection.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/documents/domain/document_filter.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:equatable/equatable.dart';

class DocumentLibrary extends Equatable {
  const DocumentLibrary({
    required this.documents,
    required this.folders,
    required this.filter,
  });

  final List<ScanDocument> documents;
  final List<DocumentFolder> folders;
  final DocumentFilter filter;

  int get totalPages =>
      documents.fold<int>(0, (sum, document) => sum + document.pageCount);

  int get recentCount {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return documents
        .where((document) => document.createdAt.isAfter(cutoff))
        .length;
  }

  List<ScanDocument> sorted(DocumentSort sort) {
    final items = [...visible];
    items.sort((a, b) {
      return switch (sort) {
        DocumentSort.name => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
        DocumentSort.createdAt => b.createdAt.compareTo(a.createdAt),
        DocumentSort.modifiedAt => b.modifiedAt.compareTo(a.modifiedAt),
      };
    });
    return items;
  }

  List<ScanDocument> get recent {
    final items = [...documents];
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items.take(8).toList();
  }

  List<ScanDocument> get visible {
    final query = filter.query.trim().toLowerCase();
    return documents.where((document) {
      final matchesScope = switch (filter.scope) {
        LibraryScope.all => true,
        LibraryScope.favorites => document.isFavorite,
        LibraryScope.folder => document.folderId == filter.folderId,
      };
      if (!matchesScope) return false;
      if (query.isEmpty) return true;
      final folderName = folders
          .where((folder) => folder.id == document.folderId)
          .map((folder) => folder.name)
          .firstOrNull;
      return document.name.toLowerCase().contains(query) ||
          document.tags.any((tag) => tag.toLowerCase().contains(query)) ||
          document.ocrContent.toLowerCase().contains(query) ||
          (folderName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  DocumentFolder? folderById(String id) {
    for (final folder in folders) {
      if (folder.id == id) return folder;
    }
    return null;
  }

  @override
  List<Object?> get props => [documents, folders, filter];
}

class SearchHit extends Equatable {
  const SearchHit({required this.document, required this.snippet});

  final ScanDocument document;
  final String? snippet;

  @override
  List<Object?> get props => [document, snippet];
}

List<SearchHit> searchDocuments({
  required List<ScanDocument> documents,
  required List<DocumentFolder> folders,
  required String query,
}) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return const [];

  final hits = <SearchHit>[];
  for (final document in documents) {
    final folderName = folders
        .where((folder) => folder.id == document.folderId)
        .map((folder) => folder.name)
        .firstOrNull;
    final haystacks = <String>[
      document.name,
      ?folderName,
      ...document.tags,
      document.ocrContent,
    ];
    final match = haystacks.any(
      (value) => value.toLowerCase().contains(needle),
    );
    if (!match) continue;
    hits.add(
      SearchHit(
        document: document,
        snippet:
            _snippet(document.ocrContent, needle) ??
            (document.name.toLowerCase().contains(needle) ? null : folderName),
      ),
    );
  }
  return hits;
}

String? _snippet(String content, String needle) {
  if (content.isEmpty) return null;
  final lower = content.toLowerCase();
  final index = lower.indexOf(needle);
  if (index < 0) return null;
  final start = index - 28 < 0 ? 0 : index - 28;
  final end = (index + needle.length + 42).clamp(0, content.length);
  final prefix = start > 0 ? '…' : '';
  final suffix = end < content.length ? '…' : '';
  return '$prefix${content.substring(start, end).trim()}$suffix';
}
