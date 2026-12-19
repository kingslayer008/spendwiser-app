import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/skin/spend_skin.dart';

/// Rounded clip + backdrop blur for frosted-glass surfaces.
///
/// No-op for non-glass skins so Classic, Neobrutalism, and Clay stay untouched.
class GlassBlur extends StatelessWidget {
  const GlassBlur({
    super.key,
    required this.borderRadius,
    required this.child,
    this.sigma,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final double? sigma;

  @override
  Widget build(BuildContext context) {
    final s = context.skin;
    if (!s.isGlass) return child;
    final effectiveSigma = sigma ?? s.blurSigma;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: effectiveSigma,
          sigmaY: effectiveSigma,
        ),
        child: child,
      ),
    );
  }
}

/// Complete frosted-glass surface with backdrop refraction, translucent frost
/// gradient, directional specular rim highlight, and soft ambient lift shadow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.borderRadius,
    required this.child,
    this.padding,
    this.tint,
    this.gradient,
    this.borderWidth = 1.15,
    this.sigma,
    this.shadows,
    this.showTopGlint = true,
    this.clip = false,
    this.blur = true,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? tint;
  final Gradient? gradient;
  final double borderWidth;
  final double? sigma;
  final List<BoxShadow>? shadows;
  final bool showTopGlint;
  final bool clip;

  /// Enables a real [BackdropFilter] (on by default for frosted depth). Pass
  /// `false` only for tiny chips where the blur is not perceptible.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final dark = c.dark;

    final Gradient fillGradient;
    if (gradient != null) {
      fillGradient = gradient!;
    } else if (blur) {
      // Blurred surfaces keep the thin refracted tint tuned for BackdropFilter.
      fillGradient = tint != null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: dark ? 0.14 : 0.44),
                  tint!,
                ),
                tint!,
              ],
            )
          : c.cardGradient;
    } else {
      // Without a live BackdropFilter the low-alpha glass pane would let too
      // much unfiltered aurora through, hurting legibility and the frosted
      // feel. Composite it over a soft frosted base instead.
      final frostBase = dark
          ? const Color(0xAB101A39)
          : const Color(0xBFFFFFFF);
      final effectiveTint = tint != null
          ? Color.alphaBlend(tint!, frostBase)
          : frostBase;
      final highlightAlpha = dark ? 0.16 : 0.64;
      fillGradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0, 0.36, 0.78, 1],
        colors: [
          Color.alphaBlend(
            Colors.white.withValues(alpha: highlightAlpha),
            effectiveTint,
          ),
          effectiveTint,
          Color.alphaBlend(
            const Color(0xFF756ACF).withValues(alpha: dark ? 0.09 : 0.055),
            effectiveTint,
          ),
          Color.alphaBlend(
            const Color(0xFFACEAFF).withValues(alpha: dark ? 0.12 : 0.19),
            effectiveTint,
          ),
        ],
      );
    }

    final body = CustomPaint(
      foregroundPainter: _GlassSpecularBorderPainter(
        borderRadius: borderRadius,
        dark: dark,
        strokeWidth: borderWidth,
        showTopGlint: showTopGlint,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: fillGradient,
          borderRadius: borderRadius,
        ),
        clipBehavior: clip ? Clip.antiAlias : Clip.none,
        child: child,
      ),
    );

    final blurred = blur
        ? GlassBlur(
            borderRadius: borderRadius,
            sigma: sigma,
            child: body,
          )
        : body;

    Widget surface = blurred;
    if (shadows != null && shadows!.isNotEmpty) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: shadows,
        ),
        child: blurred,
      );
    }
    return RepaintBoundary(child: surface);
  }
}

/// Paints a directional specular glass rim (bright top-left reflection fading
/// across the middle and catching a soft secondary edge glint bottom-right)
/// plus an optional crisp inner top specular sheen.
class _GlassSpecularBorderPainter extends CustomPainter {
  const _GlassSpecularBorderPainter({
    required this.borderRadius,
    required this.dark,
    required this.strokeWidth,
    required this.showTopGlint,
  });

  final BorderRadius borderRadius;
  final bool dark;
  final double strokeWidth;
  final bool showTopGlint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(strokeWidth * 0.5);

    final rimGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0.0, 0.38, 0.68, 1.0],
      colors: dark
          ? [
              Colors.white.withValues(alpha: 0.46),
              Colors.white.withValues(alpha: 0.14),
              Colors.white.withValues(alpha: 0.08),
              Colors.white.withValues(alpha: 0.24),
            ]
          : [
              Colors.white.withValues(alpha: 0.94),
              Colors.white.withValues(alpha: 0.42),
              const Color(0xFF334175).withValues(alpha: 0.12),
              Colors.white.withValues(alpha: 0.66),
            ],
    );

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = rimGradient.createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    if (showTopGlint && size.width > 48 && size.height > 28) {
      final inset = rrect.deflate(strokeWidth);
      final glintRect = Rect.fromLTWH(
        inset.left + inset.tlRadiusX * 0.35,
        inset.top,
        (inset.width - (inset.tlRadiusX + inset.trRadiusX) * 0.35)
            .clamp(0.0, size.width),
        1.2,
      );
      if (glintRect.width > 8) {
        final glintPaint = Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: dark ? 0.34 : 0.78),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(glintRect);
        canvas.drawRect(glintRect, glintPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlassSpecularBorderPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.dark != dark ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.showTopGlint != showTopGlint;
}
