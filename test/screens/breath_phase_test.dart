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
}
