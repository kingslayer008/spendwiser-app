import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/skin/spend_skin.dart';
import 'clay_surface.dart';
import 'pressable.dart';

class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;

    final thumb = s.isClay
        ? ClaySurface(
            borderRadius: BorderRadius.circular(99),
            depth: 0.55,
            color: value ? Colors.white : c.c1,
            shadows: [
              BoxShadow(
                color: c.shadow,
                offset: const Offset(0, 2),
                blurRadius: 5,
              ),
            ],
            child: const SizedBox(width: 20, height: 20),
          )
        : Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: s.isNeobrutalism
                  ? (value ? s.bentoInk : c.tx)
                  : (value ? c.aci : (s.isGlass ? Colors.white : c.tx)),
              shape: BoxShape.circle,
              border: s.isNeobrutalism
                  ? Border.all(color: s.border, width: 1.5)
                  : null,
              boxShadow: s.isGlass
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          );

    final trackChild = AnimatedAlign(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      child: thumb,
    );

    if (s.isClay) {
      return Pressable(
        onTap: () => onChanged(!value),
        scale: 0.92,
        child: SizedBox(
          width: 48,
          height: 28,
          child: ClaySurface(
            borderRadius: BorderRadius.circular(99),
            recessed: !value,
            depth: 0.55,
            color: value ? c.ac : c.c2,
            sculpt: false,
            gradient: value ? c.accentGradient : null,
            padding: const EdgeInsets.all(3),
            shadows: value
                ? [
                    BoxShadow(
                      color: c.ac.withValues(alpha: 0.30),
                      blurRadius: 12,
                      spreadRadius: -2,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const <BoxShadow>[],
            child: trackChild,
          ),
        ),
      );
    }

    return Pressable(
      onTap: () => onChanged(!value),
      scale: 0.92,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: s.useGradients ? null : (value ? c.ac : c.c2),
          gradient: s.useGradients
              ? (value
                    ? c.accentGradient
                    : LinearGradient(colors: [c.c2, c.c2]))
              : null,
          borderRadius: BorderRadius.circular(99),
          border: s.isNeobrutalism
              ? Border.all(color: s.border, width: s.thinBorderWidth)
              : (s.isGlass
                    ? Border.all(
                        color: value
                            ? Colors.white.withValues(alpha: c.dark ? 0.38 : 0.72)
                            : c.glassEdge,
                        width: 1,
                      )
                    : null),
          boxShadow: s.isNeobrutalism
              ? (value ? s.hardShadow(offset: s.smallShadowOffset) : null)
              : (value
                    ? [
                        BoxShadow(
                          color: c.ac.withValues(alpha: s.isGlass ? 0.32 : 0.2),
                          blurRadius: s.isGlass ? 14 : 12,
                          spreadRadius: -2,
                        ),
                      ]
                    : null),
        ),
        child: trackChild,
      ),
    );
  }
}
