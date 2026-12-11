import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/documents/domain/document_filter.dart';
import 'package:docuscan/features/documents/domain/document_library.dart';
import 'package:docuscan/features/folders/data/default_folders.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class DocumentLibraryController extends Notifier<DocumentLibrary> {
  static const _uuid = Uuid();

  @override
  DocumentLibrary build() {
    return const DocumentLibrary(
      documents: [],
      folders: DefaultFolders.all,
      filter: DocumentFilter(),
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

  void upsert(ScanDocument document) {
    final documents = [...state.documents];
    final index = documents.indexWhere((item) => item.id == document.id);
    if (index >= 0) {
      documents[index] = document;
    } else {
      documents.insert(0, document);
    }
    state = DocumentLibrary(
      documents: documents,
      folders: state.folders,
      filter: state.filter,
    );
  }

  void delete(String id) {
    state = DocumentLibrary(
      documents: state.documents
          .where((document) => document.id != id)
          .toList(),
      folders: state.folders,
      filter: state.filter,
    );
  }

  void toggleFavorite(String id) {
    state = DocumentLibrary(
      documents: [
        for (final document in state.documents)
          if (document.id == id)
            document.copyWith(
              isFavorite: !document.isFavorite,
              modifiedAt: DateTime.now(),
            )
          else
            document,
      ],
      folders: state.folders,
      filter: state.filter,
    );
  }

  void rename(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = DocumentLibrary(
      documents: [
        for (final document in state.documents)
          if (document.id == id)
            document.copyWith(name: trimmed, modifiedAt: DateTime.now())
          else
            document,
      ],
      folders: state.folders,
      filter: state.filter,
    );
  }

  void createFolder(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final folder = DocumentFolder(
      id: 'folder.${_uuid.v4()}',
      name: trimmed,
      isDefault: false,
    );
    state = DocumentLibrary(
      documents: state.documents,
      folders: [...state.folders, folder],
      filter: state.filter,
    );
  }

  void renameFolder(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = DocumentLibrary(
      documents: state.documents,
      folders: [
        for (final folder in state.folders)
          if (folder.id == id) folder.copyWith(name: trimmed) else folder,
      ],
      filter: state.filter,
    );
  }

  void deleteFolder(String id) {
    if (DefaultFolders.all.any((folder) => folder.id == id)) return;
    state = DocumentLibrary(
      documents: [
        for (final document in state.documents)
          if (document.folderId == id)
            document.copyWith(folderId: DefaultFolders.other.id)
          else
            document,
      ],
      folders: state.folders.where((folder) => folder.id != id).toList(),
      filter: state.filter.folderId == id
          ? const DocumentFilter()
          : state.filter,
    );
  }

  ScanDocument? byId(String id) {
    for (final document in state.documents) {
      if (document.id == id) return document;
    }
    return null;
  }
}

final documentLibraryProvider =
    NotifierProvider<DocumentLibraryController, DocumentLibrary>(
      DocumentLibraryController.new,
    );
