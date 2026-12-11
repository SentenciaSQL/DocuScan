import 'package:docuscan/features/documents/data/document_repository.dart';
import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/documents/domain/document_filter.dart';
import 'package:docuscan/features/documents/domain/document_library.dart';
import 'package:docuscan/features/folders/data/default_folders.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class DocumentLibraryController extends Notifier<DocumentLibrary> {
  static const _uuid = Uuid();

  DocumentRepository get _repo => ref.read(documentRepositoryProvider);

  @override
  DocumentLibrary build() {
    return ref.read(initialLibraryProvider);
  }

  Future<void> reload() async {
    final filter = state.filter;
    final loaded = await _repo.loadLibrary();
    state = DocumentLibrary(
      documents: loaded.documents,
      folders: loaded.folders,
      filter: filter,
    );
  }

  void setFilter(DocumentFilter filter) {
    state = DocumentLibrary(
      documents: state.documents,
      folders: state.folders,
      filter: filter,
    );
  }

  void setQuery(String query) {
    setFilter(state.filter.copyWith(query: query));
  }

  void showAll() {
    setFilter(
      state.filter.copyWith(scope: LibraryScope.all, clearFolder: true),
    );
  }

  void showFavorites() {
    setFilter(
      state.filter.copyWith(scope: LibraryScope.favorites, clearFolder: true),
    );
  }

  void showFolder(String folderId) {
    setFilter(
      state.filter.copyWith(scope: LibraryScope.folder, folderId: folderId),
    );
  }

  Future<void> upsert(ScanDocument document) async {
    await _repo.upsertDocument(document);
    await reload();
  }

  Future<void> delete(String id) async {
    final document = byId(id);
    if (document != null) {
      await _repo.deleteDocument(document);
    }
    await reload();
  }

  Future<void> toggleFavorite(String id) async {
    final document = byId(id);
    if (document == null) return;
    await _repo.updateDocument(
      document.copyWith(
        isFavorite: !document.isFavorite,
        modifiedAt: DateTime.now(),
      ),
    );
    await reload();
  }

  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    final document = byId(id);
    if (trimmed.isEmpty || document == null) return;
    await _repo.updateDocument(
      document.copyWith(name: trimmed, modifiedAt: DateTime.now()),
    );
    await reload();
  }

  Future<void> moveToFolder(String id, String folderId) async {
    final document = byId(id);
    if (document == null) return;
    await _repo.updateDocument(
      document.copyWith(folderId: folderId, modifiedAt: DateTime.now()),
    );
    await reload();
  }

  Future<void> setTags(String id, List<String> tags) async {
    final document = byId(id);
    if (document == null) return;
    await _repo.updateDocument(
      document.copyWith(tags: tags, modifiedAt: DateTime.now()),
    );
    await reload();
  }

  Future<void> updateOcr(String id, String ocrContent) async {
    final document = byId(id);
    if (document == null) return;
    await _repo.updateDocument(
      document.copyWith(ocrContent: ocrContent, modifiedAt: DateTime.now()),
    );
    await reload();
  }

  Future<void> createFolder(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final folder = DocumentFolder(
      id: 'folder.${_uuid.v4()}',
      name: trimmed,
      isDefault: false,
    );
    await _repo.insertFolder(folder);
    await reload();
  }

  Future<void> renameFolder(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _repo.renameFolder(id, trimmed);
    await reload();
  }

  Future<void> deleteFolder(String id) async {
    if (DefaultFolders.all.any((folder) => folder.id == id)) return;
    await _repo.deleteFolder(id);
    await reload();
  }

  ScanDocument? byId(String id) {
    for (final document in state.documents) {
      if (document.id == id) return document;
    }
    return null;
  }
}

final initialLibraryProvider = Provider<DocumentLibrary>((ref) {
  throw StateError('initialLibraryProvider must be overridden in bootstrap.');
});

final documentLibraryProvider =
    NotifierProvider<DocumentLibraryController, DocumentLibrary>(
      DocumentLibraryController.new,
    );
