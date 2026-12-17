import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/skin/spend_skin.dart';

/// The immersive, slowly drifting colour field behind every screen.
///
/// Mirrors `.ph:before`: four radial gradients (module tint, coral, cyan,
/// purple) animated with the 16s drift keyframe, plus an 8% noise overlay.
class AtmosphereBackground extends StatefulWidget {
  const AtmosphereBackground({
    super.key,
    required this.tint,
    required this.child,
  });

  final Color tint;
  final Widget child;

  @override
  State<AtmosphereBackground> createState() => _AtmosphereBackgroundState();
}

class _AtmosphereBackgroundState extends State<AtmosphereBackground>
    with TickerProviderStateMixin {
  late final AnimationController _drift;
  late final AnimationController _color;
  late Color _fromTint;
  late Color _toTint;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _fromTint = widget.tint;
    _toTint = widget.tint;
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _color = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = context.skin;
    // Glass and clay use a frozen, cached backdrop: animating the colour field
    // under frosted surfaces and heavy clay shadows forces a full-screen
    // repaint every frame and makes scrolling feel sluggish.
    final shouldAnimate = s.useAtmosphere && !s.isGlass && !s.isClay;
    if (shouldAnimate == _animating) return;
    _animating = shouldAnimate;
    if (shouldAnimate) {
      _drift.repeat(reverse: true);
    } else {
      _drift.stop();
    }
  }

  @override
  void didUpdateWidget(covariant AtmosphereBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tint != widget.tint) {
      _fromTint = _currentTint;
      _toTint = widget.tint;
      if (_animating) _color.forward(from: 0);
    }
  }

  Color get _currentTint =>
      Color.lerp(_fromTint, _toTint, Curves.easeOut.transform(_color.value))!;

  @override
  void dispose() {
    _drift.dispose();
    _color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;
    if (!s.useAtmosphere) {
      return ColoredBox(color: s.canvas, child: widget.child);
    }
    if (s.isGlass || s.isClay) {
      return Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: c.bg)),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AtmospherePainter(
                  tint: widget.tint,
                  base: c.bg,
                  dark: c.dark,
                  phase: 0.35,
                  glass: s.isGlass,
                  clay: s.isClay,
                ),
              ),
            ),
          ),
          if (!s.isClay)
            const Positioned.fill(
              child: RepaintBoundary(child: _NoiseOverlay()),
            ),
          widget.child,
        ],
      );
    }
    return AnimatedBuilder(
      animation: Listenable.merge([_drift, _color]),
      builder: (context, child) {
        return Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.bg)),
            Positioned.fill(
              child: CustomPaint(
                painter: _AtmospherePainter(
                  tint: _currentTint,
                  base: c.bg,
                  dark: c.dark,
                  phase: Curves.easeInOut.transform(_drift.value),
                  glass: s.isGlass,
                  clay: s.isClay,
                ),
              ),
            ),
            if (!s.isClay) const Positioned.fill(child: _NoiseOverlay()),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  _AtmospherePainter({
    required this.tint,
    required this.base,
    required this.dark,
    required this.phase,
    required this.glass,
    required this.clay,
  });

  final Color tint;
  final Color base;
  final bool dark;
  final double phase;
  final bool glass;
  final bool clay;

  @override
  void paint(Canvas canvas, Size size) {
    if (glass) {
      _paintGlassAurora(canvas, size);
      return;
    }
    if (clay) {
      _paintClayPastel(canvas, size);
      return;
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = base);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(phase * 0.087); // 5deg
    canvas.scale(1 + phase * 0.12);
    canvas.translate(
      -size.width / 2 - size.width * 0.05 * phase,
      -size.height / 2 + size.height * 0.04 * phase,
    );

    final intensity = dark ? 1.0 : 0.55;
    _glow(
      canvas,
      size,
      Offset(size.width * 0.82, size.height * 0.10),
      size.width * 0.38,
      tint.withValues(alpha: 0.34 * intensity),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.06, size.height * 0.52),
      size.width * 0.42,
      const Color(0xFFFF6B4A).withValues(alpha: 0.20 * intensity),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.75, size.height * 0.98),
      size.width * 0.45,
      const Color(0xFF6EE7FF).withValues(alpha: 0.22 * intensity),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.30, size.height * 0.12),
      size.width * 0.30,
      const Color(0xFFC084FC).withValues(alpha: 0.18 * intensity),
    );
    canvas.restore();
  }

  /// Glassmorphism gets a vivid, luminous aurora orb field so the low-opacity
  /// frosted panes above it visibly refract color and depth.
  void _paintGlassAurora(Canvas canvas, Size size) {
    final bg = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width * 0.25, size.height),
      dark
          ? const [Color(0xFF040714), Color(0xFF091233), Color(0xFF060A1E)]
          : const [Color(0xFFE7EDFF), Color(0xFFF3E8FF), Color(0xFFE4F6FF)],
      const [0, 0.52, 1],
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = bg);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(phase * 0.08);
    canvas.scale(1 + phase * 0.11);
    canvas.translate(
      -size.width / 2 - size.width * 0.045 * phase,
      -size.height / 2 + size.height * 0.04 * phase,
    );

    final k = dark ? 1.0 : 0.82;
    // Distinct, saturated luminous orbs that visibly refract through glass.
    _glow(
      canvas,
      size,
      Offset(size.width * 0.84, size.height * 0.10),
      size.width * 0.58,
      const Color(0xFF22D3EE).withValues(alpha: 0.62 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.10, size.height * 0.22),
      size.width * 0.54,
      const Color(0xFF7C3AED).withValues(alpha: 0.56 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.78, size.height * 0.68),
      size.width * 0.56,
      const Color(0xFFEC4899).withValues(alpha: 0.48 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.18, size.height * 0.86),
      size.width * 0.52,
      const Color(0xFF3B82F6).withValues(alpha: 0.52 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.48, size.height * 0.44),
      size.width * 0.42,
      const Color(0xFF2DD4BF).withValues(alpha: 0.28 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.52, size.height * 0.16),
      size.width * 0.36,
      tint.withValues(alpha: 0.34 * k),
    );

    // Crisp inner cores behind hero/nav areas for unmistakable glass refraction.
    _glow(
      canvas,
      size,
      Offset(size.width * 0.76, size.height * 0.18),
      size.width * 0.24,
      const Color(0xFF67E8F9).withValues(alpha: 0.40 * k),
    );
    _glow(
      canvas,
      size,
      Offset(size.width * 0.24, size.height * 0.56),
      size.width * 0.26,
      const Color(0xFFC084FC).withValues(alpha: 0.36 * k),
    );
    canvas.restore();

    // Soft diagonal specular sheen across the backdrop.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          [
            Colors.white.withValues(alpha: dark ? 0.08 : 0.32),
            Colors.white.withValues(alpha: 0),
          ],
          const [0, 0.58],
        ),
    );
  }

  /// Claymorphism sits on a matte pastel field with soft candy-like blobs,
  /// giving the puffy surfaces a gentle tinted light to mould around.
  void _paintClayPastel(Canvas canvas, Size size) {
    final bg = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width * 0.6, size.height),
      dark
          ? const [Color(0xFF1A1730), Color(0xFF231E3F)]
          : const [Color(0xFFF1EAFF), Color(0xFFE7DFF8)],
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = bg);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(phase * 0.045);
    canvas.scale(1 + phase * 0.08);
    canvas.translate(
      -size.width / 2 - size.width * 0.03 * phase,
      -size.height / 2 + size.height * 0.03 * phase,
    );

    final k = dark ? 0.42 : 1.0;
    if (dark) {
      _glow(
        canvas,
        size,
        Offset(size.width * 0.85, size.height * 0.12),
        size.width * 0.62,
        const Color(0xFF8B7BD8).withValues(alpha: 0.30 * k),
      );
      _glow(
        canvas,
        size,
        Offset(size.width * 0.12, size.height * 0.35),
        size.width * 0.58,
        const Color(0xFFD88C7A).withValues(alpha: 0.24 * k),
      );
      _glow(
        canvas,
        size,
        Offset(size.width * 0.78, size.height * 0.88),
        size.width * 0.60,
        const Color(0xFF5FB3A8).withValues(alpha: 0.26 * k),
      );
    } else {
      _glow(
        canvas,
        size,
        Offset(size.width * 0.88, size.height * 0.08),
        size.width * 0.62,
        const Color(0xFFFFC9B5).withValues(alpha: 0.46 * k),
      );
      _glow(
        canvas,
        size,
        Offset(size.width * 0.08, size.height * 0.35),
        size.width * 0.58,
        const Color(0xFFC7B8FF).withValues(alpha: 0.42 * k),
      );
      _glow(
        canvas,
        size,
        Offset(size.width * 0.80, size.height * 0.9),
        size.width * 0.58,
        const Color(0xFFB8F2E0).withValues(alpha: 0.38 * k),
      );
      _glow(
        canvas,
        size,
        Offset(size.width * 0.25, size.height * 0.08),
        size.width * 0.42,
        const Color(0xFFFFE7A8).withValues(alpha: 0.34 * k),
      );
    }
    canvas.restore();

    // Soft top-left key light for the moulded look.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width * 0.8, size.height * 0.7),
          [
            Colors.white.withValues(alpha: dark ? 0.05 : 0.28),
            Colors.white.withValues(alpha: 0),
          ],
          const [0, 0.6],
        ),
    );
  }

  void _glow(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    Color color,
  ) {
    final shader = ui.Gradient.radial(
      center,
      radius,
      [color, color.withValues(alpha: 0)],
      const [0, 1],
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.tint != tint ||
      oldDelegate.base != base ||
      oldDelegate.dark != dark ||
      oldDelegate.glass != glass ||
      oldDelegate.clay != clay;
}

class _NoiseOverlay extends StatelessWidget {
  const _NoiseOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _NoisePainter(), size: Size.infinite),
    );
  }
}

class _NoisePainter extends CustomPainter {
  _NoisePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(11);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.035);
    for (var i = 0; i < 900; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 0.6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
