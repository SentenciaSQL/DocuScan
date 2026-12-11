import 'dart:io';

import 'package:docuscan/features/documents/data/app_database.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/documents/domain/document_filter.dart';
import 'package:docuscan/features/documents/domain/document_library.dart';
import 'package:docuscan/features/folders/data/default_folders.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class DocumentRepository {
  DocumentRepository(this._db);

  final AppDatabase _db;
  final _uuid = const Uuid();

  Future<DocumentLibrary> loadLibrary() async {
    await _db.seedDefaultFolders();
    final folderRows = await _db.select(_db.folders).get();
    final documentRows = await (_db.select(
      _db.documents,
    )..orderBy([(row) => OrderingTerm.desc(row.createdAt)])).get();
    final pageRows = await _db.select(_db.pages).get();
    final pagesByDocument = <String, List<Page>>{};
    for (final page in pageRows) {
      pagesByDocument.putIfAbsent(page.documentId, () => []).add(page);
    }
    for (final pages in pagesByDocument.values) {
      pages.sort((a, b) => a.pageIndex.compareTo(b.pageIndex));
    }
    return DocumentLibrary(
      documents: [
        for (final row in documentRows)
          _toDocument(row, pagesByDocument[row.id] ?? const []),
      ],
      folders: [
        for (final row in folderRows)
          DocumentFolder(id: row.id, name: row.name, isDefault: row.isDefault),
      ],
      filter: const DocumentFilter(),
    );
  }

  Future<void> upsertDocument(ScanDocument document) async {
    await _db
        .into(_db.documents)
        .insertOnConflictUpdate(
          DocumentsCompanion(
            id: Value(document.id),
            name: Value(document.name),
            createdAt: Value(document.createdAt),
            modifiedAt: Value(document.modifiedAt),
            pageCount: Value(document.pageCount),
            folderId: Value(document.folderId),
            source: Value(document.source.name),
            thumbnailPath: Value(document.thumbnailPath),
            localFilePath: Value(document.localFilePath),
            pdfPath: Value(document.pdfPath),
            ocrContent: Value(document.ocrContent),
            isFavorite: Value(document.isFavorite),
            tags: Value(document.tags.join(',')),
          ),
        );
    await (_db.delete(
      _db.pages,
    )..where((row) => row.documentId.equals(document.id))).go();
    for (var index = 0; index < document.pagePaths.length; index++) {
      await _db
          .into(_db.pages)
          .insert(
            PagesCompanion.insert(
              id: '${document.id}.$index',
              documentId: document.id,
              pageIndex: index,
              imagePath: document.pagePaths[index],
            ),
          );
    }
  }

  Future<void> updateDocument(ScanDocument document) =>
      upsertDocument(document);

  Future<void> deleteDocument(ScanDocument document) async {
    await (_db.delete(
      _db.documents,
    )..where((row) => row.id.equals(document.id))).go();
    await _deleteIfExists(document.thumbnailPath);
    await _deleteIfExists(document.pdfPath);
    await _deleteIfExists(document.localFilePath);
    for (final path in document.pagePaths) {
      await _deleteIfExists(path);
    }
    final folder = document.pagePaths.isEmpty
        ? null
        : Directory(p.dirname(document.pagePaths.first));
    if (folder != null && folder.existsSync()) {
      final leftover = await folder.list().toList();
      if (leftover.isEmpty) {
        await folder.delete();
      }
    }
  }

  Future<void> insertFolder(DocumentFolder folder) {
    return _db
        .into(_db.folders)
        .insert(
          FoldersCompanion.insert(
            id: folder.id,
            name: folder.name,
            isDefault: Value(folder.isDefault),
          ),
        );
  }

  Future<void> renameFolder(String id, String name) {
    return (_db.update(_db.folders)..where((row) => row.id.equals(id))).write(
      FoldersCompanion(name: Value(name)),
    );
  }

  Future<void> deleteFolder(String id) async {
    if (DefaultFolders.all.any((folder) => folder.id == id)) return;
    await (_db.update(_db.documents)..where((row) => row.folderId.equals(id)))
        .write(DocumentsCompanion(folderId: Value(DefaultFolders.other.id)));
    await (_db.delete(_db.folders)..where((row) => row.id.equals(id))).go();
  }

  String newId() => _uuid.v4();

  ScanDocument _toDocument(Document row, List<Page> pages) {
    return ScanDocument(
      id: row.id,
      name: row.name,
      createdAt: row.createdAt,
      modifiedAt: row.modifiedAt,
      pageCount: row.pageCount,
      folderId: row.folderId,
      source: DocumentSource.values.firstWhere(
        (value) => value.name == row.source,
        orElse: () => DocumentSource.scan,
      ),
      thumbnailPath: row.thumbnailPath,
      localFilePath: row.localFilePath,
      pdfPath: row.pdfPath,
      ocrContent: row.ocrContent,
      isFavorite: row.isFavorite,
      tags: row.tags.isEmpty
          ? const []
          : row.tags.split(',').where((tag) => tag.isNotEmpty).toList(),
      pagePaths: [for (final page in pages) page.imagePath],
    );
  }

  Future<void> _deleteIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw StateError('AppDatabase must be overridden in bootstrap.');
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(ref.watch(appDatabaseProvider));
});
