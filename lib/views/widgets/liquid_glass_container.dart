import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final BorderRadius? customBorderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Color tintColor;
  final double fillAlphaTop;
  final double fillAlphaBottom;
  final bool useBackdropFilter;
  final bool showShadow;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.customBorderRadius,
    this.blurSigma = 2.0,
    this.padding,
    this.width,
    this.height,
    this.tintColor = Colors.white,
    this.fillAlphaTop = 0.24,
    this.fillAlphaBottom = 0.10,
    this.useBackdropFilter = true,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = customBorderRadius ?? BorderRadius.circular(borderRadius);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(-2, -2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (useBackdropFilter) ...[
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              // Distorsi pembiasan lensa optik di sepanjang tepian kaca.
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) {
                      return const SizedBox.shrink();
                    }
                    final cx = w / 2;
                    final cy = h / 2;
                    final matrix = Matrix4.identity()
                      ..translateByDouble(cx, cy, 0, 1)
                      ..scaleByDouble(1.045, 1.045, 1, 1)
                      ..translateByDouble(-cx, -cy, 0, 1);

                    return ClipPath(
                      clipper: _GlassRimClipper(
                        borderRadius: radius,
                        rimWidth: 12,
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.matrix(matrix.storage),
                        child: const SizedBox.expand(),
                      ),
                    );
                  },
                ),
              ),
            ],
            CustomPaint(
              painter: _LiquidGlassRimPainter(borderRadius: radius),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tintColor.withValues(alpha: fillAlphaTop),
                      tintColor.withValues(alpha: fillAlphaBottom),
                    ],
                  ),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassRimClipper extends CustomClipper<Path> {
  final BorderRadius borderRadius;
  final double rimWidth;

  const _GlassRimClipper({
    required this.borderRadius,
    required this.rimWidth,
  });

  @override
  Path getClip(Size size) {
    final outer = Rect.fromLTWH(0, 0, size.width, size.height);
    final inset = rimWidth.clamp(0.0, size.shortestSide / 3);
    final inner = outer.deflate(inset);

    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(borderRadius.toRRect(outer))
      ..addRRect(borderRadius.toRRect(inner));
  }

  @override
  bool shouldReclip(covariant _GlassRimClipper oldClipper) {
    return oldClipper.borderRadius != borderRadius ||
        oldClipper.rimWidth != rimWidth;
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  final BorderRadius borderRadius;

  const _LiquidGlassRimPainter({required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect.deflate(0.6));

    // Pembiasan warna halus (cyan & emas hangat) di sepanjang tepian kaca (1px).
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.92),
          const Color(0xFF7DD3FC).withValues(alpha: 0.45),
          const Color(0xFFFDE68A).withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.88),
        ],
        stops: const [0.0, 0.32, 0.68, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    // Kilau putih tajam di tepi dalam kiri atas dan kanan bawah (efek kaca cembung 3D).
    final innerRect = rect.deflate(2.0);
    final innerRRect = borderRadius.toRRect(innerRect);

    final specularPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.92),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.80),
        ],
        stops: const [0.0, 0.22, 0.78, 1.0],
      ).createShader(innerRect);

    canvas.drawRRect(innerRRect, specularPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius;
  }
}
