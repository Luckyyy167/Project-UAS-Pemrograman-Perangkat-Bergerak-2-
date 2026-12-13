import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassContainer extends StatefulWidget {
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
  final bool enableShimmer;
  final bool isHighlighted;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.customBorderRadius,
    this.blurSigma = 4.0,
    this.padding,
    this.width,
    this.height,
    this.tintColor = Colors.white,
    this.fillAlphaTop = 0.24,
    this.fillAlphaBottom = 0.10,
    this.useBackdropFilter = true,
    this.showShadow = true,
    this.enableShimmer = false,
    this.isHighlighted = false,
  });

  @override
  State<LiquidGlassContainer> createState() => _LiquidGlassContainerState();
}

class _LiquidGlassContainerState extends State<LiquidGlassContainer>
    with SingleTickerProviderStateMixin {
  AnimationController? _shimmerController;

  @override
  void initState() {
    super.initState();
    if (widget.enableShimmer) {
      _shimmerController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..forward();
    }
  }

  @override
  void dispose() {
    _shimmerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius =
        widget.customBorderRadius ?? BorderRadius.circular(widget.borderRadius);

    final isLime = widget.tintColor == const Color(0xFFA7F34D) ||
        widget.tintColor == const Color(0xFFB4F84A) ||
        widget.tintColor == const Color(0xFFD2F55C) ||
        (widget.tintColor.g > 0.7 && widget.tintColor.b < 0.6);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOutQuart,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: widget.showShadow
            ? [
                if (widget.isHighlighted && isLime)
                  BoxShadow(
                    color: const Color(0xFF84CC16).withValues(alpha: 0.38),
                    blurRadius: 18,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  )
                else if (widget.isHighlighted)
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                    blurRadius: 14,
                    spreadRadius: 0,
                    offset: const Offset(0, 5),
                  )
                else
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (widget.useBackdropFilter) ...[
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: widget.blurSigma,
                    sigmaY: widget.blurSigma,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              // Efek refraksi ringan di tepian kaca.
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
              painter: _LiquidGlassRimPainter(
                borderRadius: radius,
                highlighted: widget.isHighlighted,
              ),
              child: Container(
                padding: widget.padding,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.tintColor.withValues(alpha: widget.fillAlphaTop),
                      widget.tintColor
                          .withValues(alpha: widget.fillAlphaBottom),
                    ],
                  ),
                ),
                child: widget.child,
              ),
            ),
            if (widget.isHighlighted)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_shimmerController != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _shimmerController!,
                    builder: (context, _) {
                      final t = Curves.easeInOut.transform(
                        _shimmerController!.value,
                      );
                      if (t >= 1.0) return const SizedBox.shrink();
                      final begin = Alignment(-2.2 + 4.4 * t, -1.2);
                      final end = Alignment(-1.2 + 4.4 * t, 1.2);
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          gradient: LinearGradient(
                            begin: begin,
                            end: end,
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.30),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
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
  final bool highlighted;

  const _LiquidGlassRimPainter({
    required this.borderRadius,
    this.highlighted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect.deflate(0.6));

    // Border tepi mengilap 1px.
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 1.3 : 1.0
      ..color = Colors.white.withValues(alpha: highlighted ? 0.90 : 0.40);

    canvas.drawRRect(rrect, rimPaint);

    // Highlight putih di tepi dalam kiri atas & kanan bawah.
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
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.highlighted != highlighted;
  }
}

class AmbientGlassBackground extends StatefulWidget {
  static bool enableLoop = true;

  const AmbientGlassBackground({super.key});

  @override
  State<AmbientGlassBackground> createState() => _AmbientGlassBackgroundState();
}

class _AmbientGlassBackgroundState extends State<AmbientGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    if (AmbientGlassBackground.enableLoop) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFECFDF5),
              Color(0xFFE4F9BE),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOutSine.transform(_controller.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                _AmbientOrb(
                  alignment: Alignment(-0.85 + 0.35 * t, -0.75 + 0.25 * t),
                  size: 320,
                  color: const Color(0x66D9F99D),
                ),
                _AmbientOrb(
                  alignment: Alignment(0.9 - 0.30 * t, -0.25 + 0.35 * t),
                  size: 280,
                  color: const Color(0x55A7F3D0),
                ),
                _AmbientOrb(
                  alignment: Alignment(-0.6 + 0.45 * t, 0.85 - 0.25 * t),
                  size: 300,
                  color: const Color(0x55BEF264),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final Color color;

  const _AmbientOrb({
    required this.alignment,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color,
                color.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
