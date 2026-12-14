import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Paints a subtle Sambalpuri Ikat-inspired lattice: rows of stepped diamonds
/// with "feathered" tick marks that echo the blurred edges of tie-dyed yarn.
///
/// Keep [opacity] low (0.05–0.15) so the pattern reads as texture, never as
/// decoration competing with photography.
class IkatPattern extends StatelessWidget {
  const IkatPattern({
    super.key,
    this.color = AppColors.gold,
    this.opacity = 0.12,
    this.cellSize = 36,
    this.child,
  });

  final Color color;
  final double opacity;
  final double cellSize;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: IkatPatternPainter(
        color: color.withValues(alpha: opacity),
        cellSize: cellSize,
      ),
      child: child,
    );
  }
}

class IkatPatternPainter extends CustomPainter {
  IkatPatternPainter({required this.color, required this.cellSize})
    : assert(cellSize > 0, 'cellSize must be positive');

  final Color color;
  final double cellSize;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final fill = Paint()..color = color;

    final half = cellSize / 2;
    final rows = (size.height / half).ceil() + 1;
    final cols = (size.width / cellSize).ceil() + 1;

    for (var row = 0; row < rows; row++) {
      final dy = row * half;
      final offsetX = row.isOdd ? half : 0.0;
      for (var col = 0; col < cols; col++) {
        final center = Offset(col * cellSize + offsetX, dy);
        _paintMotif(canvas, center, half * 0.78, stroke, fill);
      }
    }
  }

  void _paintMotif(
    Canvas canvas,
    Offset c,
    double r,
    Paint stroke,
    Paint fill,
  ) {
    // Outer stepped diamond: drawn as a staircase to mimic woven pixels.
    const steps = 3;
    final step = r / steps;
    final path = Path()..moveTo(c.dx, c.dy - r);
    for (var i = 1; i <= steps; i++) {
      path
        ..lineTo(c.dx + step * i, c.dy - r + step * (i - 1))
        ..lineTo(c.dx + step * i, c.dy - r + step * i);
    }
    for (var i = 1; i <= steps; i++) {
      path
        ..lineTo(c.dx + r - step * (i - 1), c.dy + step * i)
        ..lineTo(c.dx + r - step * i, c.dy + step * i);
    }
    for (var i = 1; i <= steps; i++) {
      path
        ..lineTo(c.dx - step * i, c.dy + r - step * (i - 1))
        ..lineTo(c.dx - step * i, c.dy + r - step * i);
    }
    for (var i = 1; i <= steps; i++) {
      path
        ..lineTo(c.dx - r + step * (i - 1), c.dy - step * i)
        ..lineTo(c.dx - r + step * i, c.dy - step * i);
    }
    path.close();
    canvas.drawPath(path, stroke);

    // Solid inner diamond.
    final inner = r * 0.28;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - inner)
        ..lineTo(c.dx + inner, c.dy)
        ..lineTo(c.dx, c.dy + inner)
        ..lineTo(c.dx - inner, c.dy)
        ..close(),
      fill,
    );

    // Feathered ticks at the horizontal points.
    final tick = r * 0.22;
    canvas
      ..drawLine(
        Offset(c.dx + r + 2, c.dy),
        Offset(c.dx + r + 2 + tick, c.dy),
        stroke,
      )
      ..drawLine(
        Offset(c.dx - r - 2, c.dy),
        Offset(c.dx - r - 2 - tick, c.dy),
        stroke,
      );
  }

  @override
  bool shouldRepaint(IkatPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cellSize != cellSize;
}

/// A thin decorative border strip, like the woven "anchal" edge of a saree.
class IkatBorderStrip extends StatelessWidget {
  const IkatBorderStrip({
    super.key,
    this.height = 10,
    this.color = AppColors.gold,
  });

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: IkatPattern(color: color, opacity: 0.55, cellSize: height * 2),
      ),
    );
  }
}
