import 'package:flutter/material.dart';
import '../app/theme.dart';

/// A custom clipped container that renders ticket cutout notches on the left and right edges.
class TicketContainer extends StatelessWidget {
  final Widget child;
  final double notchRadius;
  final double notchPositionFromTop;
  final Color backgroundColor;
  final Color borderColor;

  const TicketContainer({
    super.key,
    required this.child,
    this.notchRadius = 12.0,
    this.notchPositionFromTop = 130.0,
    this.backgroundColor = Colors.white,
    this.borderColor = AppTheme.border,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TicketBorderPainter(
        notchRadius: notchRadius,
        notchTop: notchPositionFromTop,
        borderColor: borderColor,
        backgroundColor: backgroundColor,
      ),
      child: ClipPath(
        clipper: _TicketClipper(
          notchRadius: notchRadius,
          notchTop: notchPositionFromTop,
        ),
        child: Container(
          color: backgroundColor,
          child: child,
        ),
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  final double notchRadius;
  final double notchTop;

  _TicketClipper({required this.notchRadius, required this.notchTop});

  @override
  Path getClip(Size size) {
    final path = Path();
    const radius = 18.0;

    // Top-left corner
    path.moveTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);

    // Top edge
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);

    // Right notch
    path.lineTo(size.width, notchTop - notchRadius);
    path.arcToPoint(
      Offset(size.width, notchTop + notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );

    // Right-bottom corner
    path.lineTo(size.width, size.height - radius);
    path.quadraticBezierTo(size.width, size.height, size.width - radius, size.height);

    // Bottom edge
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - radius);

    // Left notch
    path.lineTo(0, notchTop + notchRadius);
    path.arcToPoint(
      Offset(0, notchTop - notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(_TicketClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius || oldClipper.notchTop != notchTop;
}

class _TicketBorderPainter extends CustomPainter {
  final double notchRadius;
  final double notchTop;
  final Color borderColor;
  final Color backgroundColor;

  _TicketBorderPainter({
    required this.notchRadius,
    required this.notchTop,
    required this.borderColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _TicketClipper(notchRadius: notchRadius, notchTop: notchTop).getClip(size);

    // Draw soft shadow
    canvas.drawShadow(path, const Color(0xFF0F172A).withOpacity(0.06), 14.0, false);

    // Draw border stroke
    final paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TicketBorderPainter oldDelegate) =>
      oldDelegate.notchRadius != notchRadius ||
      oldDelegate.notchTop != notchTop ||
      oldDelegate.borderColor != borderColor;
}

/// A dashed divider line for receipts
class DashedDivider extends StatelessWidget {
  final double height;
  final Color color;
  final double dashWidth;
  final double dashSpace;

  const DashedDivider({
    super.key,
    this.height = 1,
    this.color = AppTheme.border,
    this.dashWidth = 5,
    this.dashSpace = 4,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final count = (boxWidth / (dashWidth + dashSpace)).floor();
        return SizedBox(
          width: boxWidth,
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(count, (_) {
              return SizedBox(
                width: dashWidth,
                height: height,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

