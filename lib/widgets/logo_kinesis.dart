import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tema/cores.dart';

/// Logo "KINESIS" com o traço curvo embaixo.
/// TODO: trocar por Image.asset/SvgPicture quando tiver o arquivo da logo.
class LogoKinesis extends StatelessWidget {
  final double largura;

  const LogoKinesis({super.key, this.largura = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      height: largura * 0.48,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(child: CustomPaint(painter: _TracoPainter())),
          Text(
            'KINESIS',
            style: GoogleFonts.archivo(
              fontSize: largura * 0.2,
              fontWeight: FontWeight.w900,
              letterSpacing: -largura * 0.012,
              color: const Color(0xFF1F2A2E),
            ),
          ),
        ],
      ),
    );
  }
}

class _TracoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final tinta = Paint()..color = const Color(0xFF1F2A2E);

    // curva da esquerda (sai de trás do K e desce)
    final curva = Path()
      ..moveTo(w * 0.04, h * 0.28)
      ..quadraticBezierTo(-w * 0.04, h * 0.70, w * 0.62, h * 0.72)
      ..lineTo(w * 0.60, h * 0.78)
      ..quadraticBezierTo(-w * 0.02, h * 0.80, w * 0.04, h * 0.28)
      ..close();
    canvas.drawPath(curva, tinta);

    // traço fino de baixo
    final traco = Path()
      ..moveTo(w * 0.24, h * 0.84)
      ..quadraticBezierTo(w * 0.60, h * 0.94, w * 1.0, h * 0.86)
      ..lineTo(w * 1.0, h * 0.91)
      ..quadraticBezierTo(w * 0.60, h * 0.98, w * 0.24, h * 0.84)
      ..close();
    canvas.drawPath(traco, tinta);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Linha "———— ou ————".
class DivisorOu extends StatelessWidget {
  const DivisorOu({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: corBorda)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('ou', style: TextStyle(color: corCinza)),
        ),
        Expanded(child: Divider(color: corBorda)),
      ],
    );
  }
}
