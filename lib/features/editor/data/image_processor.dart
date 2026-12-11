import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:docuscan/features/scanner/domain/scan_page.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:image/image.dart' as img;

class ImageProcessRequest {
  const ImageProcessRequest({
    required this.bytes,
    required this.edits,
    required this.quality,
  });

  final Uint8List bytes;
  final PageEdits edits;
  final int quality;
}

class ImageProcessor {
  Future<Uint8List> applyEdits({
    required Uint8List bytes,
    required PageEdits edits,
    int quality = 88,
  }) {
    return Isolate.run(
      () => _process(
        ImageProcessRequest(bytes: bytes, edits: edits, quality: quality),
      ),
    );
  }

  Future<void> applyEditsToFile({
    required String inputPath,
    required String outputPath,
    required PageEdits edits,
    int quality = 88,
  }) async {
    final bytes = await File(inputPath).readAsBytes();
    final result = await applyEdits(
      bytes: bytes,
      edits: edits,
      quality: quality,
    );
    await File(outputPath).writeAsBytes(result, flush: true);
  }

  Future<Uint8List> encodeJpeg(Uint8List bytes, {required int quality}) {
    return Isolate.run(() {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      return Uint8List.fromList(img.encodeJpg(decoded, quality: quality));
    });
  }

  Future<Uint8List> thumbnail(Uint8List bytes, {int maxWidth = 360}) {
    return Isolate.run(() {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      final resized = img.copyResize(decoded, width: maxWidth);
      return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
    });
  }
}

Uint8List _process(ImageProcessRequest request) {
  var image = img.decodeImage(request.bytes);
  if (image == null) return request.bytes;
  image = img.bakeOrientation(image);

  final turns = request.edits.rotationTurns % 4;
  if (turns != 0) {
    image = img.copyRotate(image, angle: turns * 90);
  }

  switch (request.edits.filter) {
    case DefaultImageFilter.original:
      break;
    case DefaultImageFilter.enhance:
      image = img.adjustColor(
        image,
        contrast: 1.22,
        brightness: 1.04,
        saturation: 0.82,
      );
    case DefaultImageFilter.grayscale:
      image = img.grayscale(image);
    case DefaultImageFilter.blackAndWhite:
      image = img.grayscale(image);
      image = img.adjustColor(image, contrast: 1.8, brightness: 1.05);
      for (final pixel in image) {
        final value = pixel.luminance > 150 ? 255 : 0;
        pixel
          ..r = value
          ..g = value
          ..b = value;
      }
  }

  if (request.edits.brightness != 1 || request.edits.contrast != 1) {
    image = img.adjustColor(
      image,
      brightness: request.edits.brightness,
      contrast: request.edits.contrast,
    );
  }

  return Uint8List.fromList(img.encodeJpg(image, quality: request.quality));
}
