import 'package:equatable/equatable.dart';

class DocumentFolder extends Equatable {
  const DocumentFolder({
    required this.id,
    required this.name,
    required this.isDefault,
  });

  final String id;
  final String name;
  final bool isDefault;

  DocumentFolder copyWith({String? name}) =>
      DocumentFolder(id: id, name: name ?? this.name, isDefault: isDefault);

  @override
  List<Object?> get props => [id, name, isDefault];
}
