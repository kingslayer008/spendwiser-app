import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/skin/spend_skin.dart';
import 'clay_surface.dart';
import 'glass_blur.dart';
import 'pressable.dart';

class SegmentedOption<T> {
  const SegmentedOption(this.value, this.label);
  final T value;
  final String label;
}

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.margin = const EdgeInsets.symmetric(vertical: 12),
    this.height = 38,
  });

  final List<SegmentedOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final EdgeInsetsGeometry margin;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;
    final outerRadius = BorderRadius.circular(
      s.isNeobrutalism ? 16 : (s.isClay ? 22 : (s.isGlass ? 18 : 14)),
    );
    final innerRadius = BorderRadius.circular(
      s.isNeobrutalism ? 11 : (s.isClay ? 18 : (s.isGlass ? 14 : 11)),
    );

    final row = Row(
      children: [
        for (final option in options)
          Expanded(
            child: Pressable(
              onTap: () {
                if (option.value == selected) return;
                onChanged(option.value);
              },
              scale: 0.96,
              child: _buildOption(
                context,
                option: option,
                isSelected: option.value == selected,
                innerRadius: innerRadius,
              ),
            ),
          ),
      ],
    );

    if (s.isClay) {
      return Padding(
        padding: margin,
        child: ClaySurface(
          borderRadius: outerRadius,
          recessed: true,
          depth: 0.60,
          padding: const EdgeInsets.all(4),
          child: row,
        ),
      );
    }

    if (s.isGlass) {
      return Padding(
        padding: margin,
        child: GlassSurface(
          borderRadius: outerRadius,
          padding: const EdgeInsets.all(3),
          showTopGlint: false,
          borderWidth: 1.0,
          child: row,
        ),
      );
    }

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.c1,
        borderRadius: outerRadius,
        border: Border.all(
          color: s.isNeobrutalism ? s.border : c.ln,
          width: s.isNeobrutalism ? s.borderWidth : 1,
        ),
        boxShadow: s.isNeobrutalism
            ? s.hardShadow(offset: const Offset(3, 3))
            : null,
      ),
      child: row,
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required SegmentedOption<T> option,
    required bool isSelected,
    required BorderRadius innerRadius,
  }) {
    final c = context.spend;
    final s = context.skin;

    final labelWidget = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          option.label,
          maxLines: 1,
          style: AppTypography.sans(
            size: 12,
            color: isSelected
                ? (s.isNeobrutalism
                      ? s.bentoInk
                      : (s.isClay || s.isGlass ? s.onPrimary : c.bg))
                : c.mu,
            weight: isSelected || s.isNeobrutalism || s.isClay
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );

    if (s.isClay && isSelected) {
      return SizedBox(
        height: height,
        child: ClaySurface(
          borderRadius: innerRadius,
          depth: 0.65,
          color: s.primary,
          gradient: c.accentGradient,
          shadows: [
            BoxShadow(
              color: s.primary.withValues(alpha: c.dark ? 0.30 : 0.35),
              offset: const Offset(0, 4),
              blurRadius: 10,
              spreadRadius: -2,
            ),
          ],
          child: Center(child: labelWidget),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected
            ? (s.isNeobrutalism
                  ? s.primary
                  : (s.isGlass ? null : (s.isClay ? s.primary : c.tx)))
            : Colors.transparent,
        gradient: isSelected && s.isGlass ? c.accentGradient : null,
        borderRadius: innerRadius,
        border: s.isNeobrutalism && isSelected
            ? Border.all(color: s.border, width: 2)
            : (s.isGlass && isSelected
                  ? Border.all(
                      color: Colors.white.withValues(
                        alpha: c.dark ? 0.38 : 0.72,
                      ),
                      width: 1,
                    )
                  : null),
        boxShadow: s.isGlass && isSelected
            ? [
                BoxShadow(
                  color: c.ac.withValues(alpha: 0.28),
                  blurRadius: 14,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: labelWidget,
    );
  }
}
