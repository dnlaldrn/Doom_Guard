import 'package:doomtrack/cappy.dart';
import 'package:doomtrack/screens/activities_screen.dart';
import 'package:doomtrack/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Activities shows Cappy reading above the list', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: sodiumTheme(Brightness.dark), home: const ActivitiesScreen()));
    final cappy = tester.widget<Cappy>(find.byType(Cappy));
    expect([cappy.pose, cappy.size], [CappyPose.read, 160]);
    expect(tester.getTopLeft(find.byType(Cappy)).dy, lessThan(tester.getTopLeft(find.text('Stretch')).dy));
  });
}
