import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/skin/spend_skin.dart';
import 'clay_surface.dart';
import 'glass_blur.dart';

/// 30px curved, drag-to-dismiss sheet with the prototype's 20px gutter.
Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isDismissible = true,
  bool enableDrag = true,
  bool scrollable = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    barrierColor: context.skin.isGlass
        ? Colors.black.withValues(alpha: context.spend.dark ? 0.52 : 0.30)
        : Colors.black.withValues(alpha: context.skin.isClay ? 0.42 : 0.55),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 280),
    ),
    builder: (sheetContext) => AppBottomSheet(
      scrollable: scrollable,
      child: Builder(builder: builder),
    ),
  );
}

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.scrollable = true,
  });

  final Widget child;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final c = context.spend;
    final s = context.skin;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.88;
    final handle = Center(
      child: Container(
        width: s.isNeobrutalism || s.isClay ? 48 : 40,
        height: s.isNeobrutalism || s.isClay ? 5 : 4,
        decoration: BoxDecoration(
          color: s.isNeobrutalism
              ? s.border
              : (s.isGlass ? c.glassEdge : c.c2),
          borderRadius: BorderRadius.circular(9),
        ),
      ),
    );
    final radius = BorderRadius.vertical(top: Radius.circular(s.sheetRadius));

    final innerBody = SafeArea(
      top: false,
      child: scrollable
          ? SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [handle, const SizedBox(height: 16), child],
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                children: [
                  handle,
                  const SizedBox(height: 16),
                  Expanded(child: child),
                ],
              ),
            ),
    );

    final Widget sheet;
    if (s.isClay) {
      sheet = ConstrainedBox(
        constraints: scrollable
            ? BoxConstraints(maxHeight: maxHeight)
            : BoxConstraints(minHeight: maxHeight, maxHeight: maxHeight),
        child: ClaySurface(
          borderRadius: radius,
          depth: 1.05,
          shadows: s.cardShadow,
          clip: true,
          child: innerBody,
        ),
      );
    } else if (s.isGlass) {
      sheet = ConstrainedBox(
        constraints: scrollable
            ? BoxConstraints(maxHeight: maxHeight)
            : BoxConstraints(minHeight: maxHeight, maxHeight: maxHeight),
        child: GlassSurface(
          borderRadius: radius,
          tint: c.dark ? const Color(0x9E0D1433) : const Color(0xCCF6F8FF),
          shadows: s.cardShadow,
          blur: true,
          clip: true,
          child: innerBody,
        ),
      );
    } else {
      sheet = Container(
        height: scrollable ? null : maxHeight,
        constraints: scrollable ? BoxConstraints(maxHeight: maxHeight) : null,
        decoration: BoxDecoration(
          color: c.c1,
          borderRadius: radius,
          border: s.isNeobrutalism
              ? Border(
                  top: BorderSide(color: s.border, width: s.borderWidth),
                  left: BorderSide(color: s.border, width: s.borderWidth),
                  right: BorderSide(color: s.border, width: s.borderWidth),
                )
              : Border(top: BorderSide(color: c.ln)),
        ),
        child: innerBody,
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: sheet,
    );
  }
}
