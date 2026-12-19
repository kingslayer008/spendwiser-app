import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Authentic 3D Claymorphism surface with:
/// - soft floating outer drop shadow,
/// - silky matte curved surface gradient,
/// - inset top-left light highlight and inset bottom-right depth cushion.
///
/// Set [recessed] to `true` for pressed-in clay wells (inputs, toggle tracks,
/// segmented control troughs) where the shadow flips to top-left inner shade.
///
/// [sculpt] selects the full blurred inset sculpting (cards, sheets, hero
/// surfaces). Small chips and pills pass `false` and use a lighter bevel, which
/// is visually indistinguishable at that size and far cheaper to paint.
class ClaySurface extends StatelessWidget {
  const ClaySurface({
    super.key,
    required this.borderRadius,
    required this.child,
    this.color,
    this.gradient,
    this.padding,
    this.depth = 1.0,
    this.recessed = false,
    this.shadows,
    this.clip = false,
    this.border,
    this.sculpt = true,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;

  /// Controls puffiness (inset shadow spread, offset, and blur).
  final double depth;

  /// When true, renders an indented / debossed clay well instead of raised clay.
  final bool recessed;

  /// Outer drop shadows; defaults to a soft ambient clay shadow when raised.
  final List<BoxShadow>? shadows;
  final bool clip;
  final Border? border;

  /// Full blurred inset sculpting. Turn off only for tiny surfaces.
  final bool sculpt;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final dark = c.dark;
    final base = color ?? (recessed ? c.c2 : c.c1);

    final fillGradient =
        gradient ??
        (recessed
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        Color.alphaBlend(
                          Colors.black.withValues(alpha: 0.16),
                          base,
                        ),
                        base,
                      ]
                    : [
                        Color.alphaBlend(
                          const Color(0xFF8C7AB8).withValues(alpha: 0.10),
                          base,
                        ),
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: 0.35),
                          base,
                        ),
                      ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.52, 1.0],
                colors: dark
                    ? [
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: 0.11),
                          base,
                        ),
                        base,
                        Color.alphaBlend(
                          Colors.black.withValues(alpha: 0.22),
                          base,
                        ),
                      ]
                    : [
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: 0.62),
                          base,
                        ),
                        base,
                        Color.alphaBlend(
                          const Color(0xFF9F8CD4).withValues(alpha: 0.16),
                          base,
                        ),
                      ],
              ));

    final outerShadows =
        shadows ??
        (recessed
            ? const <BoxShadow>[]
            : [
                BoxShadow(
                  color: dark
                      ? Colors.black.withValues(alpha: 0.46)
                      : const Color(0xFF735FA8).withValues(alpha: 0.24),
                  offset: Offset(3 * depth, 9 * depth),
                  blurRadius: 22 * depth,
                  spreadRadius: -4,
                ),
                // A tight contact shadow anchors the softer ambient shadow.
                BoxShadow(
                  color: dark ? const Color(0x52000000) : const Color(0x26917ABD),
                  offset: Offset(1 * depth, 3 * depth),
                  blurRadius: 5 * depth,
                  spreadRadius: -1,
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: dark ? 0.055 : 0.68),
                  offset: Offset(-3 * depth, -4 * depth),
                  blurRadius: 9 * depth,
                  spreadRadius: -2,
                ),
              ]);

    final content = padding == null
        ? child
        : Padding(padding: padding!, child: child);

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: fillGradient,
          borderRadius: borderRadius,
          border:
              border ??
              Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: recessed ? 0.05 : 0.10)
                    : Colors.white.withValues(alpha: recessed ? 0.35 : 0.72),
                width: 0.8,
              ),
          boxShadow: outerShadows,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          clipBehavior: clip ? Clip.antiAlias : Clip.hardEdge,
          child: CustomPaint(
            foregroundPainter: sculpt
                ? _ClayInsetShadowPainter(
                    borderRadius: borderRadius,
                    highlightColor: dark
                        ? Colors.white.withValues(
                            alpha: recessed ? 0.08 : 0.16,
                          )
                        : Colors.white.withValues(
                            alpha: recessed ? 0.72 : 0.92,
                          ),
                    shadeColor: dark
                        ? Colors.black.withValues(alpha: recessed ? 0.58 : 0.52)
                        : Color.alphaBlend(
                            const Color(
                              0xFF7A66B2,
                            ).withValues(alpha: recessed ? 0.32 : 0.34),
                            base.withValues(alpha: 0.35),
                          ).withValues(alpha: recessed ? 0.34 : 0.40),
                    depth: depth,
                    recessed: recessed,
                  )
                : _ClayBevelPainter(
                    borderRadius: borderRadius,
                    dark: dark,
                    recessed: recessed,
                  ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Paints CSS-equivalent `box-shadow: inset` highlights and depth shadows
/// inside a clipped rounded rectangle using an even-odd inverse cutout and a
/// Gaussian blur.
class _ClayInsetShadowPainter extends CustomPainter {
  const _ClayInsetShadowPainter({
    required this.borderRadius,
    required this.highlightColor,
    required this.shadeColor,
    required this.depth,
    required this.recessed,
  });

  final BorderRadius borderRadius;
  final Color highlightColor;
  final Color shadeColor;
  final double depth;
  final bool recessed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    final d = depth.clamp(0.4, 1.5);
    final hiOffset = recessed
        ? Offset(-3.5 * d, -3.5 * d)
        : Offset(5.0 * d, 5.0 * d);
    final shOffset = recessed
        ? Offset(4.0 * d, 4.0 * d)
        : Offset(-5.5 * d, -6.0 * d);
    final hiSigma = (recessed ? 4.0 : 5.5) * d;
    final shSigma = (recessed ? 5.0 : 7.0) * d;

    final pad = (shSigma * 3) + 24;
    final outerRect = Rect.fromLTWH(
      -pad,
      -pad,
      size.width + pad * 2,
      size.height + pad * 2,
    );

    final inversePath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outerRect)
      ..addRRect(rrect);

    canvas.save();
    canvas.clipRRect(rrect);

    // Inner depth cushion (bottom-right when raised, top-left when recessed).
    canvas.save();
    canvas.translate(shOffset.dx, shOffset.dy);
    canvas.drawPath(
      inversePath,
      Paint()
        ..color = shadeColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shSigma),
    );
    canvas.restore();

    // Inner specular clay highlight (top-left when raised).
    canvas.save();
    canvas.translate(hiOffset.dx, hiOffset.dy);
    canvas.drawPath(
      inversePath,
      Paint()
        ..color = highlightColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, hiSigma),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClayInsetShadowPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.shadeColor != shadeColor ||
      oldDelegate.depth != depth ||
      oldDelegate.recessed != recessed;
}

/// Lightweight bevel for small clay pieces: a bright top-left lip and a
/// bottom-right cushion drawn as plain gradient strokes (no blur filters).
class _ClayBevelPainter extends CustomPainter {
  const _ClayBevelPainter({
    required this.borderRadius,
    required this.dark,
    required this.recessed,
  });

  final BorderRadius borderRadius;
  final bool dark;
  final bool recessed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final outer = borderRadius.toRRect(rect).deflate(0.8);
    final inner = borderRadius.toRRect(rect).deflate(2.2);

    final hiBegin = recessed ? Alignment.bottomRight : Alignment.topLeft;
    final shadeBegin = recessed ? Alignment.topLeft : Alignment.bottomRight;
    final hiColor = dark
        ? Colors.white.withValues(alpha: recessed ? 0.18 : 0.32)
        : Colors.white.withValues(alpha: recessed ? 0.55 : 0.95);
    final shadeColor = dark
        ? Colors.black.withValues(alpha: recessed ? 0.36 : 0.30)
        : const Color(0xFF6E5CA6).withValues(alpha: recessed ? 0.26 : 0.22);

    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: shadeBegin,
          end: Alignment.center,
          colors: [shadeColor, shadeColor.withValues(alpha: 0)],
          stops: const [0, 0.55],
        ).createShader(rect),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..shader = LinearGradient(
          begin: hiBegin,
          end: Alignment.center,
          colors: [hiColor, hiColor.withValues(alpha: 0)],
          stops: const [0, 0.55],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _ClayBevelPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.dark != dark ||
      oldDelegate.recessed != recessed;
}
