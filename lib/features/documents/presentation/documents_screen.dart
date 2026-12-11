import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:docuscan/core/widgets/app_empty_state.dart';
import 'package:docuscan/core/widgets/app_search_field.dart';
import 'package:docuscan/core/widgets/document_tile.dart';
import 'package:docuscan/features/documents/domain/document_filter.dart';
import 'package:docuscan/features/documents/presentation/document_library_controller.dart';
import 'package:docuscan/features/folders/domain/folder.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:docuscan/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _createFolder() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New folder'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Folder name'),
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
    if (name != null) {
      ref.read(documentLibraryProvider.notifier).createFolder(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(documentLibraryProvider);
    final settings = ref.watch(settingsControllerProvider);
    final items = library.sorted(settings.sort);

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Documents',
                        style: context.texts.headlineMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: settings.viewMode == DocumentViewMode.grid
                          ? 'List view'
                          : 'Grid view',
                      onPressed: () {
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setViewMode(
                              settings.viewMode == DocumentViewMode.grid
                                  ? DocumentViewMode.list
                                  : DocumentViewMode.grid,
                            );
                      },
                      icon: Icon(
                        settings.viewMode == DocumentViewMode.grid
                            ? PhosphorIconsRegular.list
                            : PhosphorIconsRegular.squaresFour,
                      ),
                    ),
                    PopupMenuButton<DocumentSort>(
                      tooltip: 'Sort',
                      onSelected: (value) => ref
                          .read(settingsControllerProvider.notifier)
                          .setSort(value),
                      itemBuilder: (context) => [
                        for (final sort in DocumentSort.values)
                          PopupMenuItem(value: sort, child: Text(sort.label)),
                      ],
                      icon: Icon(PhosphorIconsRegular.sortAscending),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppSearchField(
                  controller: _search,
                  hint: 'Search name, folder, tags, or text',
                  onChanged: (value) => ref
                      .read(documentLibraryProvider.notifier)
                      .setQuery(value),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: library.filter.scope == LibraryScope.all,
                        onTap: () => ref
                            .read(documentLibraryProvider.notifier)
                            .showAll(),
                      ),
                      _FilterChip(
                        label: 'Favorites',
                        selected:
                            library.filter.scope == LibraryScope.favorites,
                        onTap: () => ref
                            .read(documentLibraryProvider.notifier)
                            .showFavorites(),
                      ),
                      ...library.folders.map(
                        (folder) => _FilterChip(
                          label: folder.name,
                          selected:
                              library.filter.scope == LibraryScope.folder &&
                              library.filter.folderId == folder.id,
                          onTap: () => ref
                              .read(documentLibraryProvider.notifier)
                              .showFolder(folder.id),
                          onLongPress: folder.isDefault
                              ? null
                              : () => _folderActions(context, folder),
                        ),
                      ),
                      ActionChip(
                        avatar: Icon(PhosphorIconsRegular.plus, size: 14),
                        label: const Text('New folder'),
                        onPressed: _createFolder,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: items.isEmpty
                      ? ListView(
                          children: [
                            AppEmptyState(
                              title: library.documents.isEmpty
                                  ? 'Your library is empty'
                                  : 'No matching documents',
                              message: library.documents.isEmpty
                                  ? 'Scan a page or create a folder to start organizing. Everything stays on this device.'
                                  : 'Try a different folder, clear search, or show all documents.',
                              actionLabel: library.documents.isEmpty
                                  ? 'Scan a document'
                                  : 'Clear filters',
                              onAction: library.documents.isEmpty
                                  ? () => context.go('/scan')
                                  : () {
                                      _search.clear();
                                      ref
                                          .read(
                                            documentLibraryProvider.notifier,
                                          )
                                          .showAll();
                                    },
                            ),
                          ],
                        )
                      : settings.viewMode == DocumentViewMode.grid
                      ? GridView.builder(
                          padding: const EdgeInsets.only(bottom: 24, top: 8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final document = items[index];
                            return DocumentGridCard(
                              document: document,
                              folderName:
                                  library.folderById(document.folderId)?.name ??
                                  'Library',
                              onTap: () =>
                                  context.push('/documents/${document.id}'),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24, top: 8),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final document = items[index];
                            return DocumentListTile(
                              document: document,
                              folderName:
                                  library.folderById(document.folderId)?.name ??
                                  'Library',
                              onTap: () =>
                                  context.push('/documents/${document.id}'),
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

  Future<void> _folderActions(
    BuildContext context,
    DocumentFolder folder,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(PhosphorIconsRegular.pencilSimple),
                title: const Text('Rename folder'),
                onTap: () => Navigator.pop(context, 'rename'),
              ),
              ListTile(
                leading: Icon(PhosphorIconsRegular.trash),
                title: const Text('Delete folder'),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted || action == null) return;
    if (action == 'delete') {
      ref.read(documentLibraryProvider.notifier).deleteFolder(folder.id);
      return;
    }
    final controller = TextEditingController(text: folder.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rename folder'),
          content: TextField(controller: controller, autofocus: true),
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
    if (name != null) {
      ref.read(documentLibraryProvider.notifier).renameFolder(folder.id, name);
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: FilterChip(
          selected: selected,
          label: Text(label),
          onSelected: (_) => onTap(),
          shape: const StadiumBorder(),
          showCheckmark: false,
          avatar: selected
              ? Icon(
                  PhosphorIconsFill.checkCircle,
                  size: 14,
                  color: context.colors.primary,
                )
              : null,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          side: BorderSide(
            color: selected
                ? context.colors.primary.withValues(alpha: 0.3)
                : context.colors.outline,
          ),
        ),
      ),
    );
  }
}
