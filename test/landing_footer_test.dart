import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshfarm/core/l10n/generated/app_localizations.dart';
import 'package:freshfarm/features/marketing/presentation/widgets/landing_footer.dart';
import 'package:go_router/go_router.dart';

void main() {
  for (final width in [320.0, 360.0, 1200.0]) {
    testWidgets('footer fits a $width pixel viewport', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: LandingFooter(compact: true)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('info@frshnearby.com'), findsOneWidget);
      for (final name in ['LinkedIn', 'Instagram', 'Facebook']) {
        expect(find.byTooltip(name), findsOneWidget);
      }
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Help and legal'), findsOneWidget);
      for (final link in [
        'Mission',
        'How it works',
        'Our story',
        'Interested?',
        'Privacy Policy',
        'Support',
        'Terms and Conditions',
      ]) {
        expect(find.widgetWithText(TextButton, link), findsOneWidget);
        expect(tester.widget<Text>(find.text(link)).style?.decoration, isNull);
      }
      final email = tester.getCenter(find.text('info@frshnearby.com'));
      final mission = tester.getCenter(find.text('Mission'));
      final privacy = tester.getCenter(find.text('Privacy Policy'));
      expect(mission.dx, lessThan(privacy.dx));
      if (width >= 720) {
        // Three parts side by side: logo block, sections, then help links.
        expect(email.dx, lessThan(mission.dx));
      } else {
        expect(email.dy, lessThan(mission.dy));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a section link works again on the same address', (tester) async {
    final seen = <(String?, Object?)>{};
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Builder(
            builder: (context) {
              final route = GoRouterState.of(context);
              seen.add((route.uri.queryParameters['section'], route.extra));
              return const Scaffold(body: LandingFooter(compact: true));
            },
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    for (var tap = 0; tap < 2; tap++) {
      await tester.tap(find.text('Mission'));
      await tester.pumpAndSettle();
    }
    expect(seen.where((entry) => entry.$1 == 'mission'), hasLength(2));
  });
}
