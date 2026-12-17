import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/skin/spend_skin.dart';
import 'clay_surface.dart';
import 'glass_blur.dart';
import 'pressable.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.primary = false,
    this.centered,
    this.leading,
    this.trailing,
    this.color,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    this.fontSize = 14,
    this.radius = 18,
    this.haptic = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool? centered;
  final Widget? leading;
  final Widget? trailing;
  final Color? color;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final double radius;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;
    final isCentered = centered ?? primary;
    final fg = primary ? c.aci : (color ?? c.tx);
    final primaryColor = color ?? c.ac;
    final primarySecondary = color == null
        ? c.ac2
        : AppColors.accentSecondary(color!);
    final effectiveRadius = (s.isNeobrutalism || s.isGlass || s.isClay) &&
            radius == 18
        ? s.buttonRadius
        : radius;
    final borderRadius = BorderRadius.circular(effectiveRadius);

    final row = Row(
      mainAxisAlignment: isCentered
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            textAlign: isCentered ? TextAlign.center : TextAlign.left,
            style: AppTypography.sans(
              size: fontSize,
              color: fg,
              weight: s.isNeobrutalism
                  ? FontWeight.w700
                  : (s.isClay
                        ? (primary ? FontWeight.w700 : FontWeight.w600)
                        : (primary ? FontWeight.w600 : FontWeight.w400)),
              height: 1.25,
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );

    Widget content;
    if (s.isClay) {
      final clayBase = primary
          ? primaryColor
          : (color != null
                ? Color.alphaBlend(
                    color!.withValues(alpha: c.dark ? 0.22 : 0.16),
                    c.c1,
                  )
                : c.c1);
      final clayGradient = primary
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0, 0.5, 1],
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: c.dark ? 0.18 : 0.40),
                  primaryColor,
                ),
                primaryColor,
                primarySecondary,
              ],
            )
          : null;
      content = SizedBox(
        width: double.infinity,
        child: ClaySurface(
          borderRadius: borderRadius,
          padding: padding,
          depth: primary ? 0.92 : 0.80,
          color: clayBase,
          gradient: clayGradient,
          shadows: primary
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: c.dark ? 0.34 : 0.38),
                    offset: const Offset(0, 10),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                ]
              : null,
          child: row,
        ),
      );
    } else if (s.isGlass && !primary) {
      content = SizedBox(
        width: double.infinity,
        child: GlassSurface(
          borderRadius: borderRadius,
          padding: padding,
          tint: color?.withValues(alpha: c.dark ? 0.22 : 0.18),
          showTopGlint: false,
          blur: false,
          child: row,
        ),
      );
    } else {
      content = Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: primary
              ? (s.useGradients ? null : primaryColor)
              : (s.isNeobrutalism
                    ? (color != null ? color!.withValues(alpha: 0.16) : c.c1)
                    : (color != null ? color!.withValues(alpha: 0.08) : c.c1)),
          gradient: s.useGradients
              ? (primary
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primaryColor, primarySecondary],
                      )
                    : (color != null
                          ? null
                          : (c.dark
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [c.glassTop, c.glassBottom],
                                  )
                                : null)))
              : null,
          borderRadius: borderRadius,
          border: s.isNeobrutalism
              ? Border.all(color: s.border, width: s.borderWidth)
              : (primary
                    ? (s.isGlass
                          ? Border.all(
                              color: Colors.white.withValues(
                                alpha: c.dark ? 0.36 : 0.72,
                              ),
                              width: 1.0,
                            )
                          : null)
                    : Border.all(
                        color: color?.withValues(alpha: 0.25) ?? c.ln,
                      )),
          boxShadow: s.isNeobrutalism
              ? s.buttonShadow
              : (primary
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.32),
                          blurRadius: 30,
                          spreadRadius: -12,
                          offset: const Offset(0, 12),
                        ),
                      ]
                    : null),
        ),
        child: row,
      );
    }

    if (onTap != null) {
      content = Pressable(onTap: onTap, haptic: haptic, child: content);
    }

    return Padding(padding: margin, child: content);
  }
}

/// Full-width primary CTA, matching `.btn.pri` from the prototype.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 8, top: 12),
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onTap: onTap,
      primary: true,
      margin: margin,
      leading: leading,
    );
  }
}
