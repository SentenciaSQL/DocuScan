import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/scanner/domain/scan_page.dart';
import 'package:equatable/equatable.dart';

class ScanSession extends Equatable {
  const ScanSession({
    this.pages = const [],
    this.documentId,
    this.existingName,
    this.existingCreatedAt,
    this.folderId,
    this.source = DocumentSource.scan,
    this.isFavorite = false,
    this.tags = const [],
  });

  final List<ScanPage> pages;
  final String? documentId;
  final String? existingName;
  final DateTime? existingCreatedAt;
  final String? folderId;
  final DocumentSource source;
  final bool isFavorite;
  final List<String> tags;

  bool get isEmpty => pages.isEmpty;
  bool get isEditingExisting => documentId != null;

  ScanSession copyWith({
    List<ScanPage>? pages,
    String? documentId,
    String? existingName,
    DateTime? existingCreatedAt,
    String? folderId,
    DocumentSource? source,
    bool? isFavorite,
    List<String>? tags,
  }) {
    return ScanSession(
      pages: pages ?? this.pages,
      documentId: documentId ?? this.documentId,
      existingName: existingName ?? this.existingName,
      existingCreatedAt: existingCreatedAt ?? this.existingCreatedAt,
      folderId: folderId ?? this.folderId,
      source: source ?? this.source,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
    pages,
    documentId,
    existingName,
    existingCreatedAt,
    folderId,
    source,
    isFavorite,
    tags,
  ];
}
