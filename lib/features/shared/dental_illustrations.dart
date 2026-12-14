import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class DentalToothMark extends StatelessWidget {
  const DentalToothMark({
    super.key,
    this.color = AppColors.turquoiseDark,
    this.size = 32,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Directionality.of(context) == TextDirection.rtl
          ? 'رمز السن'
          : 'Tooth symbol',
      child: CustomPaint(
        size: Size.square(size),
        painter: _ToothPainter(color),
      ),
    );
  }
}

class DentalArchArtwork extends StatelessWidget {
  const DentalArchArtwork({
    super.key,
    this.width = 180,
    this.height = 120,
    this.color = AppColors.turquoise,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Directionality.of(context) == TextDirection.rtl
          ? 'رسم توضيحي لقوس الأسنان'
          : 'Illustration of a dental arch',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, height),
          painter: _DentalArchPainter(color),
        ),
      ),
    );
  }
}

class _ToothPainter extends CustomPainter {
  const _ToothPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale, scale);

    final tooth = Path()
      ..moveTo(50, 9)
      ..cubicTo(32, 4, 14, 17, 17, 38)
      ..cubicTo(19, 52, 30, 56, 34, 68)
      ..cubicTo(37, 78, 37, 94, 43, 96)
      ..cubicTo(47, 98, 48, 81, 50, 76)
      ..cubicTo(52, 81, 53, 98, 57, 96)
      ..cubicTo(63, 94, 63, 78, 66, 68)
      ..cubicTo(70, 56, 81, 52, 83, 38)
      ..cubicTo(86, 17, 68, 4, 50, 9)
      ..close();

    canvas.drawPath(
      tooth,
      Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      tooth,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );

    final detail = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 18), const Offset(50, 42), detail);
    canvas.drawLine(const Offset(50, 42), const Offset(40, 54), detail);
    canvas.drawLine(const Offset(50, 42), const Offset(60, 54), detail);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ToothPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DentalArchPainter extends CustomPainter {
  const _DentalArchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200;
    final sy = size.height / 130;
    canvas.save();
    canvas.scale(sx, sy);

    final arch = Path()
      ..moveTo(20, 25)
      ..cubicTo(18, 78, 52, 116, 100, 116)
      ..cubicTo(148, 116, 182, 78, 180, 25);
    canvas.drawPath(
      arch,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    const teeth = <(double, double, double)>[
      (24, 30, -0.15),
      (27, 49, -0.38),
      (34, 67, -0.55),
      (45, 82, -0.68),
      (59, 94, -0.42),
      (76, 102, -0.2),
      (94, 105, 0),
      (112, 104, 0.14),
      (130, 98, 0.38),
      (146, 87, 0.6),
      (159, 71, 0.75),
      (169, 52, 0.5),
      (173, 32, 0.2),
    ];
    final enamel = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = AppColors.navy.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final (x, y, angle) in teeth) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final rect = RRect.fromRectAndRadius(
        const Rect.fromCenter(center: Offset.zero, width: 13, height: 19),
        const Radius.circular(5),
      );
      canvas.drawRRect(rect, enamel);
      canvas.drawRRect(rect, outline);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DentalArchPainter oldDelegate) =>
      oldDelegate.color != color;
}
