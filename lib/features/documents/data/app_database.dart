import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:docuscan/features/folders/data/default_folders.dart';

part 'app_database.g.dart';

class Folders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get modifiedAt => dateTime()();
  IntColumn get pageCount => integer()();
  TextColumn get folderId => text().references(Folders, #id)();
  TextColumn get source => text()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get localFilePath => text().nullable()();
  TextColumn get pdfPath => text().nullable()();
  TextColumn get ocrContent => text().withDefault(const Constant(''))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get tags => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Pages extends Table {
  TextColumn get id => text()();
  TextColumn get documentId =>
      text().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageIndex => integer()();
  TextColumn get imagePath => text()();
  TextColumn get ocrText => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Folders, Documents, Pages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'docuscan'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await seedDefaultFolders();
    },
  );

  Future<void> seedDefaultFolders() async {
    for (final folder in DefaultFolders.all) {
      await into(folders).insert(
        FoldersCompanion.insert(
          id: folder.id,
          name: folder.name,
          isDefault: Value(folder.isDefault),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}
