import 'package:docuscan/core/errors/failures.dart';
import 'package:docuscan/features/ocr/domain/ocr_result.dart';
import 'package:docuscan/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  Future<PageOcrResult> recognizeFile(
    String path, {
    OcrLanguage language = OcrLanguage.english,
  }) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(path);
      final text = await recognizer.processImage(input);
      return PageOcrResult(
        text: text.text,
        blocks: [
          for (final block in text.blocks)
            OcrBlock(
              text: block.text,
              left: block.boundingBox.left,
              top: block.boundingBox.top,
              width: block.boundingBox.width,
              height: block.boundingBox.height,
            ),
        ],
      );
    } catch (error) {
      throw OcrFailure('Text could not be read from this page.');
    } finally {
      await recognizer.close();
    }
  }
}

final ocrServiceProvider = Provider<OcrService>((ref) => OcrService());
