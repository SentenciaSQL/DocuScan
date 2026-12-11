class OcrBlock {
  const OcrBlock({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;
}

class PageOcrResult {
  const PageOcrResult({required this.text, this.blocks = const []});

  final String text;
  final List<OcrBlock> blocks;
}
