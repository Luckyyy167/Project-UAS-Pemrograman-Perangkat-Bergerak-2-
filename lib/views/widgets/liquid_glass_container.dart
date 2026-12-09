import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final double fillAlphaTop;
  final double fillAlphaBottom;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.blurSigma = 2.5,
    this.padding,
    this.width,
    this.height,
    this.fillAlphaTop = 0.24,
    this.fillAlphaBottom = 0.10,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(-3, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: const SizedBox.expand(),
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
                      borderRadius: borderRadius,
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
            CustomPaint(
              painter: _LiquidGlassRimPainter(borderRadius: borderRadius),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: fillAlphaTop),
                      Colors.white.withValues(alpha: fillAlphaBottom),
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
  final double borderRadius;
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
    final innerRadius = (borderRadius - inset).clamp(0.0, borderRadius);

    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(outer, Radius.circular(borderRadius)))
      ..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(innerRadius)));
  }

  @override
  bool shouldReclip(covariant _GlassRimClipper oldClipper) {
    return oldClipper.borderRadius != borderRadius ||
        oldClipper.rimWidth != rimWidth;
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  final double borderRadius;

  const _LiquidGlassRimPainter({required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(borderRadius),
    );

    // Pembiasan warna halus (cyan & emas hangat) di sepanjang tepian kaca.
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.96),
          const Color(0xFF7DD3FC).withValues(alpha: 0.52),
          const Color(0xFFFDE68A).withValues(alpha: 0.40),
          Colors.white.withValues(alpha: 0.90),
        ],
        stops: const [0.0, 0.32, 0.68, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    // Kilau putih tajam di tepi dalam kiri atas dan kanan bawah (efek kaca cembung 3D).
    final innerRect = rect.deflate(2.2);
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular((borderRadius - 2.0).clamp(0, borderRadius)),
    );

    final specularPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.85),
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
