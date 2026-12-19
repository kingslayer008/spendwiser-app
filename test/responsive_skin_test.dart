import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spendwiser_app/core/widgets/common.dart';
import 'package:spendwiser_app/core/widgets/app_card.dart';
import 'package:spendwiser_app/core/theme/app_theme.dart';
import 'package:spendwiser_app/core/theme/skin/app_skin.dart';
import 'package:spendwiser_app/data/models/app_settings.dart';

void main() {
  for (final skin in [AppSkinId.claymorphism, AppSkinId.glassmorphism]) {
    testWidgets('$skin adapts to width and text scale', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final (width, scale) in [
        (320.0, 1.0),
        (320.0, 1.6),
        (1100.0, 1.0),
      ]) {
        await tester.binding.setSurfaceSize(Size(width, 640));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(AppSettings(skin: skin)),
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: const ScreenScroll(
                    children: [
                      GlowCard(child: Text('Balance')),
                      MetricGrid(
                        children: [
                          AppCard(child: Text('Income')),
                          AppCard(child: Text('Expenses')),
                        ],
                      ),
                      BleedRow(children: [Text('Recent')]),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final grid = tester.getRect(find.byType(MetricGrid));
        expect(grid.width, width == 320 ? 296 : 760);
        expect(tester.getTopLeft(find.text('Recent')).dx, grid.left);
        final first = tester.getTopLeft(find.text('Income'));
        final second = tester.getTopLeft(find.text('Expenses'));
        expect(second.dy > first.dy, scale > 1);
      }
    });
  }
}
