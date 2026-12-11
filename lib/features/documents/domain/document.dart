import 'package:equatable/equatable.dart';

enum DocumentSource { scan, importedPdf, importedImage }

class ScanDocument extends Equatable {
  const ScanDocument({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.modifiedAt,
    required this.pageCount,
    required this.folderId,
    required this.source,
    this.thumbnailPath,
    this.localFilePath,
    this.pdfPath,
    this.ocrContent = '',
    this.isFavorite = false,
    this.tags = const [],
    this.pagePaths = const [],
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final int pageCount;
  final String folderId;
  final DocumentSource source;
  final String? thumbnailPath;
  final String? localFilePath;
  final String? pdfPath;
  final String ocrContent;
  final bool isFavorite;
  final List<String> tags;
  final List<String> pagePaths;

  bool get hasPdf => pdfPath != null && pdfPath!.isNotEmpty;

  ScanDocument copyWith({
    String? name,
    DateTime? modifiedAt,
    int? pageCount,
    String? folderId,
    String? thumbnailPath,
    String? localFilePath,
    String? pdfPath,
    String? ocrContent,
    bool? isFavorite,
    List<String>? tags,
    List<String>? pagePaths,
  }) {
    return ScanDocument(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      pageCount: pageCount ?? this.pageCount,
      folderId: folderId ?? this.folderId,
      source: source,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      localFilePath: localFilePath ?? this.localFilePath,
      pdfPath: pdfPath ?? this.pdfPath,
      ocrContent: ocrContent ?? this.ocrContent,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      pagePaths: pagePaths ?? this.pagePaths,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    createdAt,
    modifiedAt,
    pageCount,
    folderId,
    source,
    thumbnailPath,
    localFilePath,
    pdfPath,
    ocrContent,
    isFavorite,
    tags,
    pagePaths,
  ];
}
