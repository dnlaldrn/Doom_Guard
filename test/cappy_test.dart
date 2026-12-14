import 'dart:ui' show PictureRecorder;

import 'package:doomtrack/cappy.dart';
import 'package:doomtrack/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every pose paints at 64, 116 and 230', () {
    for (final pose in CappyPose.values) {
      for (final s in [64.0, 116.0, 230.0]) {
        final rec = PictureRecorder();
        CappyPainter(pose).paint(Canvas(rec), Size.square(s));
        rec.endRecording();
      }
    }
  });

  test('shouldRepaint only on a change', () {
    final a = CappyPainter(CappyPose.breathe, breath: .5);
    expect(a.shouldRepaint(CappyPainter(CappyPose.breathe, breath: .5)), isFalse);
    expect(a.shouldRepaint(CappyPainter(CappyPose.breathe, breath: .6)), isTrue);
    expect(a.shouldRepaint(CappyPainter(CappyPose.breathe, breath: .5, night: false)), isTrue);
    expect(a.shouldRepaint(CappyPainter(CappyPose.sleep, breath: .5)), isTrue);
  });

  test('breath swells the body and lifts the head', () {
    expect(cappyLook(CappyPose.breathe).bodyScale, (1.0, 1.0));
    final full = cappyLook(CappyPose.breathe, breath: 1);
    expect(full.bodyScale.$1, closeTo(1.035, 1e-9));
    expect(full.bodyScale.$2, closeTo(1.06, 1e-9));
    expect(full.headShift, const Offset(0, -4));
    expect(full.rootShift, const Offset(0, -7));
    expect(full.cushion && full.eyesClosed, isTrue);
  });

  test('breath is clamped to 0–1', () {
    expect(cappyLook(CappyPose.breathe, breath: 1.2).bodyScale, cappyLook(CappyPose.breathe, breath: 1).bodyScale);
    expect(cappyLook(CappyPose.breathe, breath: -.1).bodyScale, (1.0, 1.0));
  });

  test('pose values match cappy-vals.js', () {
    final sleep = cappyLook(CappyPose.sleep);
    expect([sleep.eyesClosed, sleep.feet, sleep.bodyRx, sleep.headShift, sleep.headTilt],
        [true, false, 66, const Offset(0, 18), -7]);
    expect(cappyLook(CappyPose.wave).pawR, (c: const Offset(156, 113), rx: 10.0, ry: 15.0, tilt: -22.0));
    final read = cappyLook(CappyPose.read);
    expect([read.book, read.glint, read.eyeRy, read.eyeCy], [true, false, 3.4, 55]);
    expect(cappyLook(CappyPose.peek).mug, isTrue);
  });

  test('Cappy is never amber', () {
    expect(cappyPalette, isNot(contains(const Color(0xFFFFA62B))));
    expect(cappyPalette, isNot(contains(const Color(0xFF9A4B00))));
  });

  testWidgets('Cappy follows the theme and hides from screen readers', (tester) async {
    for (final (b, night) in [(Brightness.light, false), (Brightness.dark, true)]) {
      // Centred, as every screen places it: a route's root would force it to fill the screen.
      await tester.pumpWidget(MaterialApp(theme: sodiumTheme(b), home: const Center(child: Cappy(CappyPose.idle, size: 116))));
      await tester.pumpAndSettle(); // MaterialApp animates a theme change
      final paint = tester.widget<CustomPaint>(find.descendant(of: find.byType(Cappy), matching: find.byType(CustomPaint)));
      expect((paint.painter! as CappyPainter).night, night);
      expect(tester.getSize(find.byType(Cappy)), const Size.square(116));
      expect(find.ancestor(of: find.byType(CustomPaint), matching: find.byType(ExcludeSemantics)), findsWidgets);
    }
  });
}
