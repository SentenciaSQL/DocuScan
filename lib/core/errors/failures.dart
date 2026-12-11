sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message);
}

class UnsupportedFileFailure extends AppFailure {
  const UnsupportedFileFailure(super.message);
}

class ScanFailure extends AppFailure {
  const ScanFailure(super.message);
}

class OcrFailure extends AppFailure {
  const OcrFailure(super.message);
}

class PdfFailure extends AppFailure {
  const PdfFailure(super.message);
}
