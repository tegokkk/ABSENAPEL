import 'package:flutter/material.dart';
import '../app/theme.dart';

/// Deterministic vector barcode strip for the digital attendance invoice.
class BarcodeStrip extends StatelessWidget {
  final int seedId;
  final double height;

  const BarcodeStrip({
    super.key,
    required this.seedId,
    this.height = 38.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarcodePainter(seed: seedId),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'SA-POLINELA-${seedId.toString().padLeft(6, '0')}',
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.2,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final int seed;

  _BarcodePainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.textPrimary.withOpacity(0.82)
      ..style = PaintingStyle.fill;

    int state = (seed * 1103515245 + 12345) & 0x7fffffff;
    double x = 8.0;
    final maxW = size.width - 8.0;

    while (x < maxW) {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final barWidth = ((state % 3) + 1) * 1.4;
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final gap = ((state % 3) + 1) * 1.5;

      if (x + barWidth <= maxW) {
        canvas.drawRect(
          Rect.fromLTWH(x, 0, barWidth, size.height),
          paint,
        );
      }
      x += barWidth + gap;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter oldDelegate) => oldDelegate.seed != seed;
}
