import 'package:docuscan/core/widgets/app_empty_state.dart';
import 'package:docuscan/core/widgets/app_search_field.dart';
import 'package:docuscan/core/widgets/document_tile.dart';
import 'package:docuscan/core/widgets/illustrations.dart';
import 'package:docuscan/features/documents/domain/document_library.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(documentLibraryProvider);
    final hits = searchDocuments(
      documents: library.documents,
      folders: library.folders,
      query: _query,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                AppSearchField(
                  controller: _controller,
                  autofocus: true,
                  hint: 'Name, folder, tags, or OCR text',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _query.trim().isEmpty
                      ? const AppEmptyState(
                          illustration: EmptyIllustrationKind.search,
                          title: 'Search the library',
                          message: 'Find documents by name, folder, tags, or text extracted from pages. Search stays on this device.',
                        )
                      : hits.isEmpty
                      ? const AppEmptyState(
                          illustration: EmptyIllustrationKind.search,
                          title: 'No matches',
                          message: 'Nothing in the local library matches that query. OCR search will get richer after scanning.',
                        )
                      : ListView.separated(
                          itemCount: hits.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final hit = hits[index];
                            return DocumentListTile(
                              document: hit.document,
                              folderName:
                                  library
                                      .folderById(hit.document.folderId)
                                      ?.name ??
                                  'Library',
                              snippet: hit.snippet,
                              onTap: () =>
                                  context.push('/documents/${hit.document.id}'),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
