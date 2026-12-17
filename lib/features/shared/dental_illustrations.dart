import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// Bundled artwork for the clinic's current service catalogue.
String? luxuryServiceImage(String serviceId) {
  const services = {
    'clear_aligners',
    'digital_implants',
    'veneers_smile_design',
    'laser_whitening',
  };
  return services.contains(serviceId)
      ? 'assets/images/luxury_$serviceId.jpg'
      : null;
}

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

class DentalServiceIcon extends StatelessWidget {
  const DentalServiceIcon({
    super.key,
    required this.artworkKey,
    required this.label,
    this.size = 34,
    this.color = AppColors.turquoiseDark,
  });

  final String artworkKey;
  final String label;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (artworkKey == 'gum_care') {
      return Semantics(
        label: label,
        child: ExcludeSemantics(
          child: DentalArchArtwork(
            width: size * 1.3,
            height: size,
            color: color,
          ),
        ),
      );
    }
    return Semantics(
      label: label,
      child: CustomPaint(
        size: Size.square(size),
        painter: _DentalServicePainter(artworkKey, color),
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

class _DentalServicePainter extends CustomPainter {
  const _DentalServicePainter(this.artworkKey, this.color);

  final String artworkKey;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    _ToothPainter(color).paint(canvas, size);
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale, scale);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (artworkKey) {
      case 'consultation':
        canvas.drawCircle(const Offset(70, 30), 11, line);
        canvas.drawLine(const Offset(78, 38), const Offset(88, 48), line);
        break;
      case 'cleaning':
        _drawSparkle(canvas, const Offset(22, 25), 7, color);
        _drawSparkle(canvas, const Offset(81, 24), 6, color);
        canvas.drawCircle(const Offset(77, 57), 3, fill);
        break;
      case 'cosmetic':
      case 'whitening':
        _drawSparkle(canvas, const Offset(20, 29), 8, color);
        _drawSparkle(canvas, const Offset(80, 34), 6, color);
        _drawSparkle(canvas, const Offset(74, 70), 4, color);
        break;
      case 'digital_implants':
        canvas.drawLine(const Offset(50, 61), const Offset(50, 88), line);
        for (final y in const [68.0, 75.0, 82.0]) {
          canvas.drawLine(Offset(45, y), Offset(55, y), line);
        }
        break;
      case 'clear_aligners':
        final aligner = Path()
          ..moveTo(25, 28)
          ..quadraticBezierTo(50, 18, 75, 28)
          ..lineTo(71, 50)
          ..quadraticBezierTo(50, 59, 29, 50)
          ..close();
        canvas.drawPath(
          aligner,
          Paint()
            ..color = AppColors.turquoise.withValues(alpha: 0.28)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(aligner, line);
        break;
      case 'veneers':
        final veneer = Path()
          ..moveTo(36, 24)
          ..quadraticBezierTo(50, 17, 64, 24)
          ..lineTo(61, 51)
          ..quadraticBezierTo(50, 58, 39, 51)
          ..close();
        canvas.drawPath(
          veneer,
          Paint()
            ..color = AppColors.turquoise.withValues(alpha: 0.3)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(veneer, line);
        break;
      case 'cosmetic_fillings':
        canvas.drawCircle(
          const Offset(60, 51),
          7,
          Paint()
            ..color = AppColors.turquoise
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(const Offset(60, 51), 7, line);
        break;
      case 'filling':
        canvas.drawCircle(
          const Offset(61, 51),
          6,
          Paint()
            ..color = AppColors.turquoise
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(const Offset(61, 51), 6, line);
        break;
      case 'root_canal':
        canvas.drawLine(const Offset(50, 34), const Offset(50, 70), line);
        canvas.drawLine(const Offset(50, 57), const Offset(42, 67), line);
        canvas.drawLine(const Offset(50, 57), const Offset(58, 67), line);
        break;
      case 'crowns_bridges':
        final crown = Path()
          ..moveTo(32, 20)
          ..lineTo(38, 9)
          ..lineTo(45, 18)
          ..lineTo(50, 7)
          ..lineTo(56, 18)
          ..lineTo(63, 9)
          ..lineTo(69, 20);
        canvas.drawPath(crown, line);
        canvas.drawLine(const Offset(32, 20), const Offset(69, 20), line);
        break;
      case 'extraction':
        canvas.drawLine(const Offset(38, 23), const Offset(49, 44), line);
        canvas.drawLine(const Offset(62, 23), const Offset(51, 44), line);
        canvas.drawArc(Rect.fromLTWH(33, 15, 15, 17), 3.4, 2.7, false, line);
        canvas.drawArc(Rect.fromLTWH(52, 15, 15, 17), 3.4, 2.7, false, line);
        break;
      case 'orthodontics':
        canvas.drawLine(const Offset(29, 47), const Offset(71, 47), line);
        for (final x in const [36.0, 47.0, 58.0, 69.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, 47), width: 7, height: 9),
              const Radius.circular(2),
            ),
            fill,
          );
        }
        break;
      default:
        _drawSparkle(canvas, const Offset(79, 25), 6, color);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DentalServicePainter oldDelegate) =>
      oldDelegate.artworkKey != artworkKey || oldDelegate.color != color;
}

void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    Offset(center.dx, center.dy - radius),
    Offset(center.dx, center.dy + radius),
    paint,
  );
  canvas.drawLine(
    Offset(center.dx - radius, center.dy),
    Offset(center.dx + radius, center.dy),
    paint,
  );
  canvas.drawLine(
    Offset(center.dx - radius * 0.55, center.dy - radius * 0.55),
    Offset(center.dx + radius * 0.55, center.dy + radius * 0.55),
    paint,
  );
  canvas.drawLine(
    Offset(center.dx + radius * 0.55, center.dy - radius * 0.55),
    Offset(center.dx - radius * 0.55, center.dy + radius * 0.55),
    paint,
  );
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
        Rect.fromCenter(center: Offset.zero, width: 13, height: 19),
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
