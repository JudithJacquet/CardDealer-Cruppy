import 'package:flutter/widgets.dart';

import '../theme/card_dealer_theme.dart';

const cruppyName = 'Cruppy';

class CruppyMark extends StatelessWidget {
  const CruppyMark({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _CruppyMarkPainter()),
      ),
    );
  }
}

class _CruppyMarkPainter extends CustomPainter {
  const _CruppyMarkPainter();

  static final Path _head = Path()
    ..moveTo(7, 33)
    ..lineTo(6, 12)
    ..quadraticBezierTo(6, 7, 10, 10)
    ..lineTo(24, 21)
    ..quadraticBezierTo(32, 18, 40, 21)
    ..lineTo(54, 10)
    ..quadraticBezierTo(58, 7, 58, 12)
    ..lineTo(57, 33)
    ..quadraticBezierTo(60, 39, 57, 46)
    ..quadraticBezierTo(54, 54, 46, 58)
    ..quadraticBezierTo(40, 61, 32, 61)
    ..quadraticBezierTo(24, 61, 18, 58)
    ..quadraticBezierTo(10, 54, 7, 46)
    ..quadraticBezierTo(4, 39, 7, 33)
    ..close();

  static final Path _eyes = Path()
    ..moveTo(15, 36)
    ..quadraticBezierTo(21, 36, 26, 41)
    ..quadraticBezierTo(22, 43, 19, 42)
    ..quadraticBezierTo(16, 40, 15, 36)
    ..close()
    ..moveTo(49, 36)
    ..quadraticBezierTo(43, 36, 38, 41)
    ..quadraticBezierTo(42, 43, 45, 42)
    ..quadraticBezierTo(48, 40, 49, 36)
    ..close();

  static final Path _nose = Path()
    ..moveTo(32, 45)
    ..lineTo(34.5, 47)
    ..lineTo(32, 49.5)
    ..lineTo(29.5, 47)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64);
    canvas.drawPath(_head, Paint()..color = CardDealerColors.black);
    canvas.drawPath(_eyes, Paint()..color = CardDealerColors.lilac);
    canvas.drawPath(_nose, Paint()..color = CardDealerColors.pink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CruppyMarkPainter oldDelegate) => false;
}
