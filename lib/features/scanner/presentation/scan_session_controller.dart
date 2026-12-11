import 'package:docuscan/features/documents/domain/document.dart';
import 'package:docuscan/features/scanner/domain/scan_page.dart';
import 'package:docuscan/features/scanner/domain/scan_session.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class ScanSessionController extends Notifier<ScanSession> {
  static const _uuid = Uuid();

  @override
  ScanSession build() => const ScanSession();

  void startNew({
    DocumentSource source = DocumentSource.scan,
    String? folderId,
  }) {
    state = ScanSession(source: source, folderId: folderId);
  }

  void loadExisting(ScanDocument document) {
    state = ScanSession(
      documentId: document.id,
      existingName: document.name,
      existingCreatedAt: document.createdAt,
      folderId: document.folderId,
      source: document.source,
      isFavorite: document.isFavorite,
      tags: document.tags,
      pages: [
        for (final path in document.pagePaths)
          ScanPage(
            id: _uuid.v4(),
            sourcePath: path,
            displayPath: path,
            edits: const PageEdits(),
            ocrText: document.ocrContent,
          ),
      ],
    );
  }

  void addImagePaths(
    List<String> paths, {
    DocumentSource? source,
    DefaultImageFilter? defaultFilter,
  }) {
    if (paths.isEmpty) return;
    final pages = [
      ...state.pages,
      for (final path in paths)
        ScanPage(
          id: _uuid.v4(),
          sourcePath: path,
          displayPath: path,
          edits: PageEdits(
            filter: defaultFilter ?? DefaultImageFilter.original,
          ),
        ),
    ];
    state = state.copyWith(pages: pages, source: source ?? state.source);
  }

  void updatePage(ScanPage page) {
    state = state.copyWith(
      pages: [
        for (final item in state.pages)
          if (item.id == page.id) page else item,
      ],
    );
  }

  void removePage(String id) {
    state = state.copyWith(
      pages: state.pages.where((page) => page.id != id).toList(),
    );
  }

  void movePage(int from, int to) {
    if (from == to || from < 0 || to < 0) return;
    final pages = [...state.pages];
    if (from >= pages.length || to >= pages.length) return;
    final page = pages.removeAt(from);
    pages.insert(to, page);
    state = state.copyWith(pages: pages);
  }

  void clear() {
    state = const ScanSession();
  }

  ScanPage? pageById(String id) {
    for (final page in state.pages) {
      if (page.id == id) return page;
    }
    return null;
  }
}

final scanSessionProvider =
    NotifierProvider<ScanSessionController, ScanSession>(
      ScanSessionController.new,
    );
