import 'package:doomtrack/nudge/intention.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('round-trips', () => expect(Intention.parse(const Intention('a@1', 15).toString()), const Intention('a@1', 15)));

  test('bad strings give null', () {
    for (final s in [null, '', 'a@1', 'a@1|', 'a@1|x', '|5', 'a@1|0', 'a@1|-5']) {
      expect(Intention.parse(s), isNull, reason: '$s');
    }
  });

  test('limit uses the intention only for its session', () {
    expect(limitFor('a@1', const Intention('a@1', 5), 600), 300);
    expect(limitFor('a@2', const Intention('a@1', 5), 600), 600); // stale choice from an earlier session
    expect(limitFor('a@1', null, 600), 600);
  });

  test('saved intention loads back', () async {
    SharedPreferences.setMockInitialValues({});
    await saveIntention(const Intention('a@1', 30));
    expect(await loadIntention(), const Intention('a@1', 30));
  });

  test('corrupt stored value loads as null', () async {
    SharedPreferences.setMockInitialValues({'intention': 'garbage'});
    expect(await loadIntention(), isNull);
  });
}
