import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'app_colors.dart';

/// CustomPainter para Blobs 3D orgánicos con gradientes metálicos e iluminación especular
class MetallicBlobWidget extends StatefulWidget {
  final double size;
  final List<Color> colors;
  final bool animate;

  const MetallicBlobWidget({
    super.key,
    this.size = 200.0,
    this.colors = const [
      AppColors.electricBlue,
      AppColors.cyberPurple,
      AppColors.magentaPink,
    ],
    this.animate = true,
  });

  @override
  State<MetallicBlobWidget> createState() => _MetallicBlobWidgetState();
}

class _MetallicBlobWidgetState extends State<MetallicBlobWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _MetallicBlobPainter(
            progress: _controller.value,
            colors: widget.colors,
          ),
        );
      },
    );
  }
}

class _MetallicBlobPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;

  _MetallicBlobPainter({
    required this.progress,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    final path = Path();
    const int points = 8;
    final angleStep = (math.pi * 2) / points;

    for (int i = 0; i <= points; i++) {
      final angle = i * angleStep;
      // Ondulación orgánica pseudo-3D
      final offsetFactor = math.sin(angle * 3 + progress * math.pi * 2) * 0.12 +
          math.cos(angle * 2 - progress * math.pi * 2) * 0.08;
      final currentRadius = radius * (1.0 + offsetFactor);

      final x = center.dx + currentRadius * math.cos(angle);
      final y = center.dy + currentRadius * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Gradiente metálico principal
    final gradient = LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Resplandor exterior (glow)
    final glowPaint = Paint()
      ..color = colors.first.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    // Reflejo especular blanco 3D (luz metálica superior)
    final specularPath = Path();
    final specCenter = Offset(center.dx - radius * 0.3, center.dy - radius * 0.3);
    specularPath.addOval(
      Rect.fromCenter(
        center: specCenter,
        width: radius * 0.65,
        height: radius * 0.35,
      ),
    );

    final specularPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawPath(specularPath, specularPaint);
  }

  @override
  bool shouldRepaint(covariant _MetallicBlobPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Fondo con Grid Retro-Tech (Líneas finas a 32px)
class RetroGridBackground extends StatelessWidget {
  final Widget child;

  const RetroGridBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _GridPainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gridPink
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double step = 32.0;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
