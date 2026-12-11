import 'package:docuscan/app/theme/app_colors.dart';
import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:material_ui/material_ui.dart';

enum EmptyIllustrationKind { library, search, scan }

class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({super.key, required this.kind, this.size = 148});

  final EmptyIllustrationKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IllustrationPainter(
          kind: kind,
          teal: context.colors.primary,
          paper: context.colors.surface,
          ink: context.colors.onSurface.withValues(alpha: 0.12),
          wash: context.colors.primary.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}

class ScanHeroArt extends StatelessWidget {
  const ScanHeroArt({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IllustrationPainter(
          kind: EmptyIllustrationKind.scan,
          teal: Colors.white,
          paper: Colors.white.withValues(alpha: 0.18),
          ink: Colors.white.withValues(alpha: 0.35),
          wash: Colors.white.withValues(alpha: 0.08),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.document_scanner_rounded,
        color: Colors.white,
        size: 20,
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter({
    required this.kind,
    required this.teal,
    required this.paper,
    required this.ink,
    required this.wash,
  });

  final EmptyIllustrationKind kind;
  final Color teal;
  final Color paper;
  final Color ink;
  final Color wash;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(8), const Radius.circular(28)),
      Paint()..color = wash,
    );

    final page = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.52, size.height * 0.52),
        width: size.width * 0.42,
        height: size.height * 0.54,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(page, Paint()..color = paper);
    canvas.drawRRect(
      page,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final linePaint = Paint()
      ..color = teal.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final left = page.left + 14;
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(left, page.top + 22 + i * 14),
        Offset(page.right - 16 - (i == 3 ? 18 : 0), page.top + 22 + i * 14),
        linePaint,
      );
    }

    if (kind != EmptyIllustrationKind.search) {
      _corner(canvas, Offset(page.left - 6, page.top - 6), true, true);
      _corner(canvas, Offset(page.right + 6, page.top - 6), false, true);
      _corner(canvas, Offset(page.left - 6, page.bottom + 6), true, false);
      _corner(canvas, Offset(page.right + 6, page.bottom + 6), false, false);
    } else {
      final glassCenter = Offset(size.width * 0.72, size.height * 0.72);
      canvas.drawCircle(
        glassCenter,
        16,
        Paint()
          ..color = teal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        glassCenter + const Offset(12, 12),
        glassCenter + const Offset(22, 22),
        Paint()
          ..color = teal
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _corner(Canvas canvas, Offset origin, bool left, bool top) {
    final paint = Paint()
      ..color = teal
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dx = left ? 16.0 : -16.0;
    final dy = top ? 16.0 : -16.0;
    canvas.drawLine(origin, origin.translate(dx, 0), paint);
    canvas.drawLine(origin, origin.translate(0, dy), paint);
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.teal != teal;
}
