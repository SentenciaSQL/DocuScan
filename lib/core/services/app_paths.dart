import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

class AppPaths {
  AppPaths({
    required this.documents,
    required this.temporary,
    required this.support,
  });

  final Directory documents;
  final Directory temporary;
  final Directory support;

  Directory get scans => Directory('${documents.path}/scans');
  Directory get pdfs => Directory('${documents.path}/pdfs');
  Directory get imports => Directory('${documents.path}/imports');
  Directory get thumbnails => Directory('${documents.path}/thumbnails');

  Future<void> ensureLibraryFolders() async {
    await Future.wait([
      scans.create(recursive: true),
      pdfs.create(recursive: true),
      imports.create(recursive: true),
      thumbnails.create(recursive: true),
    ]);
  }
}

final appPathsProvider = Provider<AppPaths>((ref) {
  throw StateError('AppPaths must be overridden in bootstrap.');
});

Future<AppPaths> loadAppPaths() async {
  final documents = await getApplicationDocumentsDirectory();
  final temporary = await getTemporaryDirectory();
  final support = await getApplicationSupportDirectory();
  final paths = AppPaths(
    documents: documents,
    temporary: temporary,
    support: support,
  );
  await paths.ensureLibraryFolders();
  return paths;
}

Future<int> directorySize(Directory directory) async {
  if (!directory.existsSync()) return 0;
  var total = 0;
  await for (final entity in directory.list(
    recursive: true,
    followLinks: false,
  )) {
    if (entity is File) {
      total += await entity.length();
    }
  }
  return total;
}
