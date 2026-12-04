import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/tema.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.tamanho = 36});
  final double tamanho;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: Size.square(tamanho), painter: _LogoPainter()),
          const SizedBox(width: 10),
          Text('Garimpinhos', style: fredoka(context, 22, cor: Paleta.of(context).pri)),
        ],
      );
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    canvas.drawCircle(const Offset(20, 20), 20, Paint()..color = const Color(0xFFF3F0DF));
    void arco(double r, Color cor, double espessura) => canvas.drawArc(
          Rect.fromCircle(center: const Offset(20, 29), radius: r),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = cor
            ..style = PaintingStyle.stroke
            ..strokeWidth = espessura,
        );
    arco(12, const Color(0xFFA5C1B1), 4);
    arco(7.5, const Color(0xFFD67D45), 4);
    arco(3, const Color(0xFFF1B4A8), 3.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CamisaPainter extends CustomPainter {
  CamisaPainter(this.p);
  final Paleta p;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    final corpo = Path()
      ..moveTo(12, 9)
      ..lineTo(17, 6)
      ..lineTo(23, 6)
      ..lineTo(28, 9)
      ..lineTo(33, 16)
      ..lineTo(28, 19)
      ..lineTo(28, 34)
      ..lineTo(12, 34)
      ..lineTo(12, 19)
      ..lineTo(7, 16)
      ..close();
    canvas.drawPath(corpo, Paint()..color = p.pri.withValues(alpha: .85));
    final gola = Path()
      ..moveTo(17, 6)
      ..cubicTo(18, 9, 22, 9, 23, 6);
    canvas.drawPath(
      gola,
      Paint()
        ..color = p.priInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CamisaPainter old) => old.p != p;
}
