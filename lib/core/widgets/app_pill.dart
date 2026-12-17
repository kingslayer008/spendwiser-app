import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/skin/spend_skin.dart';
import 'clay_surface.dart';
import 'glass_blur.dart';
import 'pressable.dart';

class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
    this.leading,
    this.trailing,
    this.color,
    this.textColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
    this.fontSize = 12,
    this.fontWeight,
    this.borderColor,
    this.radius = 99,
    this.background,
    this.haptic = true,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final Color? color;
  final Color? textColor;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final FontWeight? fontWeight;
  final Color? borderColor;
  final double radius;
  final Color? background;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;
    final activeColor = color ?? c.ac;
    final secondaryColor =
        color == null ? c.ac2 : AppColors.accentSecondary(activeColor);
    final activeGradient = s.useGradients && active && background == null
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: s.isClay
                ? [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: c.dark ? 0.2 : 0.4),
                      activeColor,
                    ),
                    activeColor,
                    secondaryColor,
                  ]
                : [activeColor, secondaryColor],
            stops: s.isClay ? const [0, 0.5, 1] : null,
          )
        : null;
    final fg =
        textColor ??
        (active
            ? c.aci
            : (s.isNeobrutalism
                  ? c.tx
                  : (s.isClay ? c.tx : (color ?? c.mu))));
    final borderRadius = BorderRadius.circular(radius);

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 5)],
        Text(
          label,
          maxLines: 1,
          style: AppTypography.sans(
            size: fontSize,
            color: fg,
            weight:
                fontWeight ??
                (s.isNeobrutalism
                    ? FontWeight.w700
                    : (s.isClay
                          ? (active ? FontWeight.w700 : FontWeight.w600)
                          : (active ? FontWeight.w600 : FontWeight.w400))),
            height: 1.2,
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 5), trailing!],
      ],
    );

    Widget content;
    if (s.isClay) {
      final clayBase =
          background ??
          (active
              ? activeColor
              : (color != null
                    ? Color.alphaBlend(
                        color!.withValues(alpha: c.dark ? 0.20 : 0.16),
                        c.c1,
                      )
                    : c.c1));
      content = ClaySurface(
        borderRadius: borderRadius,
        padding: padding,
        depth: active ? 0.72 : 0.54,
        color: clayBase,
        gradient: activeGradient,
        sculpt: false,
        shadows: [
          BoxShadow(
            color: active
                ? activeColor.withValues(alpha: c.dark ? 0.28 : 0.32)
                : c.shadow,
            offset: Offset(0, active ? 6 : 4),
            blurRadius: active ? 14 : 9,
            spreadRadius: -3,
          ),
        ],
        child: row,
      );
    } else if (s.isGlass && !active && background == null) {
      content = GlassSurface(
        borderRadius: borderRadius,
        padding: padding,
        tint: color?.withValues(alpha: c.dark ? 0.22 : 0.16),
        showTopGlint: false,
        borderWidth: 1.0,
        blur: false,
        child: row,
      );
    } else {
      final bg =
          background ??
          (active
              ? (s.useGradients ? null : activeColor)
              : (color != null
                    ? color!.withValues(alpha: s.isNeobrutalism ? 0.2 : 0.12)
                    : c.c1));
      final border = s.isNeobrutalism
          ? (borderColor ?? s.border)
          : (borderColor ??
                (s.isGlass
                    ? Colors.white.withValues(alpha: c.dark ? 0.42 : 0.75)
                    : (active ? activeColor : (color ?? c.ln))));

      content = AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          gradient: activeGradient,
          borderRadius: borderRadius,
          border: Border.all(
            color: border,
            width: s.isNeobrutalism ? s.thinBorderWidth : 1,
          ),
          boxShadow: s.isNeobrutalism
              ? (active ? s.hardShadow(offset: s.smallShadowOffset) : null)
              : (active
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(
                            alpha: s.isGlass ? 0.28 : 0.14,
                          ),
                          blurRadius: s.isGlass ? 18 : 14,
                          spreadRadius: -2,
                        ),
                      ]
                    : null),
        ),
        child: row,
      );
    }

    if (onTap == null) return content;
    return Pressable(onTap: onTap, haptic: haptic, scale: 0.95, child: content);
  }
}
