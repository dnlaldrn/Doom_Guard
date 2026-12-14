import 'package:doomtrack/cappy.dart';
import 'package:doomtrack/screens/breathing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts breathing in, small', () => expect(breathPhase(0), ('Breathe in', 0.5)));
  test('in grows to full at 4s', () => expect(breathPhase(4).$2, 1.0));
  test('hold 4–8s at full', () => expect(breathPhase(6), ('Hold', 1.0)));
  test('out 8–14s shrinks', () {
    expect(breathPhase(11), ('Breathe out', 0.75));
  });
  test('cycle repeats every 14s', () => expect(breathPhase(14 + 6), breathPhase(6)));
  test('total is 60s', () => expect(kBreathingTotal, const Duration(seconds: 60)));

  testWidgets('Remove animations does not shorten the 60s exercise', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(MaterialApp(
      home: const BreathingScreen(),
      routes: {'/activities': (_) => const Text('activities')},
    ));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('activities'), findsNothing);
    expect(find.text('50 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 51));
    await tester.pumpAndSettle();
    expect(find.text('activities'), findsOneWidget);
  });

  double cappyBreath(WidgetTester t) => t.widget<Cappy>(find.byType(Cappy)).breath;

  testWidgets('Cappy breathes with the blinds', (tester) async {
    await tester.pumpWidget(MaterialApp(home: const BreathingScreen(), routes: {'/activities': (_) => const Text('a')}));
    await tester.pump(const Duration(seconds: 2));
    expect(cappyBreath(tester), closeTo(.5, .02)); // halfway through the 4 s in-breath
    await tester.pump(const Duration(seconds: 4));
    expect(cappyBreath(tester), 1.0); // hold
    await tester.pump(const Duration(seconds: 5));
    expect(cappyBreath(tester), closeTo(.5, .02)); // halfway through the 6 s out-breath
  });

  testWidgets('with Remove animations Cappy takes the three cut states', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(MaterialApp(home: const BreathingScreen(), routes: {'/activities': (_) => const Text('a')}));
    await tester.pump(const Duration(seconds: 1));
    expect(cappyBreath(tester), .5);
    await tester.pump(const Duration(seconds: 5));
    expect(cappyBreath(tester), 1.0);
    await tester.pump(const Duration(seconds: 4));
    expect(cappyBreath(tester), 0.0);
  });

  for (final scale in [1.15, 1.3]) {
    testWidgets('fits a small phone with system bars at text scale $scale', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      // A real phone gives the status bar and 3-button navigation bar about 72dp.
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 48);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery.withClampedTextScaling(minScaleFactor: scale, maxScaleFactor: scale, child: const BreathingScreen()),
        routes: {'/activities': (_) => const Text('a')},
      ));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(find.text('Skip')).dy, lessThanOrEqualTo(640 - 48)); // Skip stays above the nav bar
    });
  }
}
