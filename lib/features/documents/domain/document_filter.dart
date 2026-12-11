import 'package:equatable/equatable.dart';

enum LibraryScope { all, favorites, folder }

class DocumentFilter extends Equatable {
  const DocumentFilter({
    this.scope = LibraryScope.all,
    this.folderId,
    this.query = '',
  });

  final LibraryScope scope;
  final String? folderId;
  final String query;

  DocumentFilter copyWith({
    LibraryScope? scope,
    String? folderId,
    bool clearFolder = false,
    String? query,
  }) {
    return DocumentFilter(
      scope: scope ?? this.scope,
      folderId: clearFolder ? null : folderId ?? this.folderId,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [scope, folderId, query];
}
