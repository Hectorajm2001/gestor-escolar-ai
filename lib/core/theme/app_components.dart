import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'app_colors.dart';
import 'app_typography.dart';

/// Card Neo-Brutalista con borde de 2px, 0px radius y sombra dura offset (4x4)
class NeoCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderWidth;
  final double shadowOffset;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const NeoCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor = AppColors.borderBlack,
    this.shadowColor = AppColors.magentaPink,
    this.borderWidth = 2.0,
    this.shadowOffset = 4.0,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: Offset(shadowOffset, shadowOffset),
              blurRadius: 0, // Sombra dura, no difusa
              spreadRadius: 0,
            ),
          ],
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.surfaceContainer,
            border: Border.all(
              color: borderColor,
              width: borderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Botón de alto contraste Neo-Brutalista (0px radius, sombra sólida)
class NeoButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final bool isDanger;
  final Color? customColor;
  final double height;

  const NeoButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isSecondary = false,
    this.isDanger = false,
    this.customColor,
    this.height = 48.0,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    Color shadow;

    if (widget.isDanger) {
      bg = AppColors.magentaPink;
      fg = AppColors.deepVoid;
      border = Colors.black;
      shadow = AppColors.electricBlue;
    } else if (widget.isSecondary) {
      bg = AppColors.surfaceContainerLowest;
      fg = widget.customColor ?? AppColors.electricBlueTint;
      border = widget.customColor ?? AppColors.electricBlue;
      shadow = AppColors.borderBlack;
    } else {
      bg = widget.customColor ?? AppColors.magentaPink;
      fg = AppColors.deepVoid;
      border = Colors.black;
      shadow = AppColors.electricBlue;
    }

    final double offset = _isPressed ? 1.0 : 4.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        height: widget.height,
        transform: Matrix4.translationValues(
          _isPressed ? 3.0 : 0.0,
          _isPressed ? 3.0 : 0.0,
          0.0,
        ),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: shadow,
              offset: Offset(offset, offset),
              blurRadius: 0,
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 2.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: fg, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label.toUpperCase(),
                style: AppTypography.buttonText.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estrella de 8 puntas - Marca de agua e identidad Stitch
class NeoStar8 extends StatelessWidget {
  final double size;
  final Color color;

  const NeoStar8({
    super.key,
    this.size = 24.0,
    this.color = AppColors.magentaPink,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _Star8Painter(color: color),
    );
  }
}

class _Star8Painter extends CustomPainter {
  final Color color;
  _Star8Painter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.42;
    const int points = 8;
    const double step = math.pi / points;

    for (int i = 0; i < 2 * points; i++) {
      final r = (i % 2 == 0) ? outerRadius : innerRadius;
      final angle = i * step - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Separador de patrón "X" decorativo
class NeoXDivider extends StatelessWidget {
  final int count;
  final Color color;

  const NeoXDivider({
    super.key,
    this.count = 12,
    this.color = AppColors.magentaPink,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          count,
          (index) => Text(
            '✕',
            style: TextStyle(
              color: color.withOpacity(0.6),
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de Progreso Tipo Liquid Blob
class NeoLiquidProgressBar extends StatelessWidget {
  final double value; // 0.0 a 1.0
  final double height;
  final Color? color;

  const NeoLiquidProgressBar({
    super.key,
    required this.value,
    this.height = 14.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border.all(color: Colors.black, width: 2.0),
      ),
      child: Stack(
        children: [
          FractionallySizedBox(
            widthFactor: clamped,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color ?? AppColors.electricBlue,
                    AppColors.magentaPink,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
