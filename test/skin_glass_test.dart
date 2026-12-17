import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendwiser_app/core/theme/app_colors.dart';
import 'package:spendwiser_app/core/theme/app_theme.dart';
import 'package:spendwiser_app/core/theme/app_typography.dart';
import 'package:spendwiser_app/core/theme/skin/app_skin.dart';
import 'package:spendwiser_app/core/theme/skin/skin_registry.dart';
import 'package:spendwiser_app/core/widgets/app_button.dart';
import 'package:spendwiser_app/core/widgets/app_card.dart';
import 'package:spendwiser_app/core/widgets/app_pill.dart';
import 'package:spendwiser_app/core/widgets/app_toggle.dart';
import 'package:spendwiser_app/core/widgets/clay_surface.dart';
import 'package:spendwiser_app/core/widgets/common.dart';
import 'package:spendwiser_app/core/widgets/glass_blur.dart';
import 'package:spendwiser_app/core/widgets/premium_sheet.dart';
import 'package:spendwiser_app/core/widgets/segmented_control.dart';
import 'package:spendwiser_app/data/models/app_settings.dart';

Widget _themedHarness(AppSettings settings, Widget child) {
  AppTypography.fontMode = settings.font;
  AppTypography.skinId = settings.effectiveSkin;
  return MaterialApp(
    theme: AppTheme.build(settings),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  tearDown(() {
    AppTypography.fontMode = AppFontMode.dmSans;
    AppTypography.skinId = AppSkinId.classic;
  });

  group('glassmorphism skin', () {
    test('resolves frosted, blurred tokens in dark and light', () {
      final dark = SkinRegistry.resolve(
        skinId: AppSkinId.glassmorphism,
        dark: true,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );
      final light = SkinRegistry.resolve(
        skinId: AppSkinId.glassmorphism,
        dark: false,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );

      for (final skin in [dark, light]) {
        expect(skin.id, AppSkinId.glassmorphism);
        expect(skin.isGlass, isTrue);
        expect(skin.isNeobrutalism, isFalse);
        expect(skin.useBlur, isTrue);
        expect(skin.useGradients, isTrue);
        expect(skin.useAtmosphere, isTrue);
        expect(skin.blurSigma, greaterThanOrEqualTo(18));
        // Frosted surfaces are translucent over the aurora backdrop.
        expect(skin.surface.a, lessThan(1.0));
        expect(skin.surfaceAlt.a, lessThan(1.0));
        expect(skin.cardRadius, greaterThan(22));
      }

      // Dark frosted panes stay low-opacity so aurora refraction shows through.
      expect(dark.surface.a, lessThan(0.35));
      expect(dark.canvas, isNot(light.canvas));
      expect(dark.surface, isNot(light.surface));
      expect(dark.ink, isNot(light.ink));

      final colors = SpendColors.fromSkin(dark);
      expect(colors.glass, isTrue);
      expect(colors.cardGradient.colors, hasLength(2));
      expect(colors.glassEdge.a, greaterThan(0));
    });

    test('other skins stay unaffected', () {
      final classic = SkinRegistry.resolve(
        skinId: AppSkinId.classic,
        dark: true,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );
      final neo = SkinRegistry.resolve(
        skinId: AppSkinId.neobrutalism,
        dark: true,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );
      expect(classic.isGlass, isFalse);
      expect(neo.isGlass, isFalse);
      expect(SpendColors.fromSkin(classic).glass, isFalse);
      expect(classic.blurSigma, 18);
    });

    test('settings round-trip glassmorphism as the active or mixed skin', () {
      final settings = const AppSettings().copyWith(
        skin: AppSkinId.glassmorphism,
        mixAndMatchSkins: true,
        darkSkin: AppSkinId.glassmorphism,
        lightSkin: AppSkinId.glassmorphism,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.skin, AppSkinId.glassmorphism);
      expect(restored.darkSkin, AppSkinId.glassmorphism);
      expect(restored.lightSkin, AppSkinId.glassmorphism);
      expect(restored.effectiveSkin, AppSkinId.glassmorphism);
      expect(AppSkinId.fromId(restored.skin.id), AppSkinId.glassmorphism);
    });

    testWidgets('renders GlassSurface without per-widget blur loops', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      for (final mode in [AppThemeMode.dark, AppThemeMode.light]) {
        await tester.pumpWidget(
          _themedHarness(
            AppSettings(
              skin: AppSkinId.glassmorphism,
              theme: mode,
              font: AppFontMode.mono,
            ),
            Column(
              children: [
                const GlowCard(child: Text('Hero Glass')),
                const AppCard(child: Text('Body Glass')),
                const MetricTile(label: 'Income', value: '₹50k'),
                AppButton(label: 'Primary', primary: true, onTap: () {}),
                AppButton(label: 'Secondary', onTap: () {}),
                const AppPill(label: 'Filter'),
                AppToggle(value: true, onChanged: (_) {}),
                SegmentedControl<int>(
                  options: const [
                    SegmentedOption(0, 'One'),
                    SegmentedOption(1, 'Two'),
                  ],
                  selected: 0,
                  onChanged: (_) {},
                ),
                PremiumField(controller: controller, hint: 'Amount'),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(GlassSurface), findsWidgets);
        // Cards, sheets and the hero keep a real frosted backdrop blur; only
        // tiny chips skip it. Assert the blur is present rather than exact count.
        expect(find.byType(BackdropFilter), findsWidgets);
        expect(find.byType(ClaySurface), findsNothing);
      }

      // Large fixed surfaces can still opt into a real backdrop blur.
      await tester.pumpWidget(
        _themedHarness(
          const AppSettings(
            skin: AppSkinId.glassmorphism,
            font: AppFontMode.mono,
          ),
          const GlassSurface(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            blur: true,
            child: SizedBox(width: 200, height: 120),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('claymorphism skin', () {
    test('resolves puffy pastel tokens with dual soft shadows', () {
      final dark = SkinRegistry.resolve(
        skinId: AppSkinId.claymorphism,
        dark: true,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );
      final light = SkinRegistry.resolve(
        skinId: AppSkinId.claymorphism,
        dark: false,
        accent: AppColors.ac,
        font: AppFontMode.dmSans,
      );

      for (final skin in [dark, light]) {
        expect(skin.id, AppSkinId.claymorphism);
        expect(skin.isClay, isTrue);
        expect(skin.isNeobrutalism, isFalse);
        expect(skin.isGlass, isFalse);
        expect(skin.useBlur, isFalse);
        expect(skin.useGradients, isTrue);
        expect(skin.useAtmosphere, isTrue);
        expect(skin.blurSigma, 0);
        expect(skin.cardRadius, greaterThanOrEqualTo(30));
        expect(skin.heroRadius, greaterThanOrEqualTo(36));
        expect(skin.buttonRadius, greaterThanOrEqualTo(24));
        // Highlight + drop shadow tokens stay available.
        expect(skin.cardShadow.length, 2);
        expect(skin.buttonShadow.length, 2);
        expect(skin.navShadow.length, 2);
        // Matte clay surfaces are opaque, not frosted.
        expect(skin.surface.a, 1.0);
      }

      expect(dark.canvas, isNot(light.canvas));
      expect(dark.surface, isNot(light.surface));
      expect(dark.ink, isNot(light.ink));

      final colors = SpendColors.fromSkin(light);
      expect(colors.clay, isTrue);
      expect(colors.glass, isFalse);
      expect(colors.cardGradient.colors, hasLength(3));
      expect(colors.clayRim.a, greaterThan(0));
    });

    test('settings round-trip claymorphism as the active or mixed skin', () {
      final settings = const AppSettings().copyWith(
        skin: AppSkinId.claymorphism,
        mixAndMatchSkins: true,
        darkSkin: AppSkinId.claymorphism,
        lightSkin: AppSkinId.claymorphism,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.skin, AppSkinId.claymorphism);
      expect(restored.darkSkin, AppSkinId.claymorphism);
      expect(restored.lightSkin, AppSkinId.claymorphism);
      expect(restored.effectiveSkin, AppSkinId.claymorphism);
      expect(AppSkinId.values.length, 4);
    });

    testWidgets(
      'renders raised and recessed ClaySurface across core widgets',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
          await tester.pumpWidget(
            _themedHarness(
              AppSettings(
                skin: AppSkinId.claymorphism,
                theme: mode,
                font: AppFontMode.mono,
              ),
              Column(
                children: [
                  const GlowCard(child: Text('Hero Clay')),
                  const AppCard(child: Text('Body Clay')),
                  const MetricTile(label: 'Income', value: '₹50k'),
                  AppButton(label: 'Primary', primary: true, onTap: () {}),
                  AppButton(label: 'Secondary', onTap: () {}),
                  const AppPill(label: 'Filter'),
                  AppToggle(value: false, onChanged: (_) {}),
                  SegmentedControl<int>(
                    options: const [
                      SegmentedOption(0, 'One'),
                      SegmentedOption(1, 'Two'),
                    ],
                    selected: 0,
                    onChanged: (_) {},
                  ),
                  PremiumField(controller: controller, hint: 'Amount'),
                ],
              ),
            ),
          );

          final clayFinder = find.byType(ClaySurface);
          expect(clayFinder, findsWidgets);
          expect(find.byType(GlassSurface), findsNothing);

          final clayWidgets = tester.widgetList<ClaySurface>(clayFinder);
          expect(clayWidgets.any((w) => !w.recessed), isTrue);
          expect(clayWidgets.any((w) => w.recessed), isTrue);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });
}
