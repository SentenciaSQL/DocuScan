import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:docuscan/core/errors/failures.dart';
import 'package:docuscan/core/services/app_paths.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

class CaptureService {
  CaptureService(this._paths);

  final AppPaths _paths;
  final _uuid = const Uuid();
  final _picker = ImagePicker();

  Future<List<String>> scanDocuments({
    ScannerSource source = ScannerSource.cameraAndGallery,
  }) async {
    try {
      final result = await CunningDocumentScanner.scanDocuments(
        noOfPages: 50,
        scannerSource: source,
        output: ScanOutput.images,
      );
      if (result == null || result.images.isEmpty) return const [];
      return await _persistTemp(result.images);
    } on CunningDocumentScannerException catch (error) {
      if (error.code == 'permission_denied') {
        throw const PermissionFailure(
          'Camera access is needed to scan documents. You can enable it in Settings.',
        );
      }
      throw ScanFailure(error.message);
    }
  }

  Future<List<String>> pickGalleryImages() async {
    final files = await _picker.pickMultiImage(imageQuality: 95);
    if (files.isEmpty) return const [];
    return _persistTemp(files.map((file) => file.path).toList());
  }

  Future<String?> pickSingleImageFromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 95,
    );
    if (file == null) return null;
    final copied = await _persistTemp([file.path]);
    return copied.first;
  }

  Future<List<String>> pickImagesFromFiles() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png'],
    );
    if (files.isEmpty) return const [];
    final paths = [
      for (final file in files)
        if (file.path != null) file.path!,
    ];
    if (paths.isEmpty) return const [];
    return _persistTemp(paths);
  }

  Future<String?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    final path = file?.path;
    if (path == null) return null;
    if (!path.toLowerCase().endsWith('.pdf')) {
      throw const UnsupportedFileFailure('Choose a PDF file.');
    }
    final destination = File(p.join(_paths.imports.path, '${_uuid.v4()}.pdf'));
    await File(path).copy(destination.path);
    return destination.path;
  }

  Future<bool> ensureCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<List<String>> _persistTemp(List<String> sources) async {
    final sessionDir = Directory(
      p.join(_paths.temporary.path, 'capture', _uuid.v4()),
    );
    await sessionDir.create(recursive: true);
    final copied = <String>[];
    for (final source in sources) {
      final ext = p.extension(source).isEmpty ? '.jpg' : p.extension(source);
      final target = File(p.join(sessionDir.path, '${_uuid.v4()}$ext'));
      await File(source).copy(target.path);
      copied.add(target.path);
    }
    return copied;
  }
}

final captureServiceProvider = Provider<CaptureService>((ref) {
  return CaptureService(ref.watch(appPathsProvider));
});
