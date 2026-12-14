import 'package:doomtrack/nudge/intention.dart';
import 'package:doomtrack/nudge/nudge_decider.dart';
import 'package:doomtrack/tracking/session.dart';
import 'package:flutter_test/flutter_test.dart';

const s0 = Session('com.instagram.android', 'Instagram', 0, 0);

bool ask(NudgeDecider d, Session? s, int nowSec, {bool bed = true}) =>
    d.shouldNudge(current: s, nowMs: nowSec * 1000, limitSec: 30, inBedtime: bed);

void main() {
  test('no nudge under limit', () => expect(ask(NudgeDecider(), s0, 20), isFalse));
  test('no nudge exactly at limit', () => expect(ask(NudgeDecider(), s0, 30), isFalse));
  test('nudge once when over limit', () {
    final d = NudgeDecider();
    expect(ask(d, s0, 31), isTrue);
    expect(ask(d, s0, 46), isFalse);
  });
  test('new session nudges again', () {
    final d = NudgeDecider();
    expect(ask(d, s0, 31), isTrue);
    expect(ask(d, const Session('com.instagram.android', 'Instagram', 100000, 0), 200), isTrue);
  });
  test('no nudge outside bedtime', () => expect(ask(NudgeDecider(), s0, 100, bed: false), isFalse));
  test('null current → false', () => expect(ask(NudgeDecider(), null, 100), isFalse));

  test('keyOf', () => expect(NudgeDecider.keyOf(s0), 'com.instagram.android@0'));
  test('asks once per session in bedtime', () {
    final d = NudgeDecider();
    expect(d.shouldAsk(current: s0, inBedtime: true, nowMs: 0, limitSec: 30), isTrue);
    expect(d.shouldAsk(current: s0, inBedtime: true, nowMs: 0, limitSec: 30), isFalse);
    expect(d.shouldAsk(current: const Session('com.instagram.android', 'Instagram', 100000, 0), inBedtime: true, nowMs: 100000, limitSec: 30), isTrue);
  });
  test('never asks outside bedtime or with no session', () {
    expect(NudgeDecider().shouldAsk(current: s0, inBedtime: false, nowMs: 0, limitSec: 30), isFalse);
    expect(NudgeDecider().shouldAsk(current: null, inBedtime: true, nowMs: 0, limitSec: 30), isFalse);
  });
  test('asking does not use up the nudge', () {
    final d = NudgeDecider()..shouldAsk(current: s0, inBedtime: true, nowMs: 0, limitSec: 30);
    expect(ask(d, s0, 31), isTrue);
  });
  test('a choice shorter than time already spent nudges once on the next tick', () {
    final d = NudgeDecider();
    final limit = limitFor(NudgeDecider.keyOf(s0), Intention(NudgeDecider.keyOf(s0), 5), 600);
    expect(d.shouldNudge(current: s0, nowMs: 480 * 1000, limitSec: limit, inBedtime: true), isTrue);
    expect(d.shouldNudge(current: s0, nowMs: 495 * 1000, limitSec: limit, inBedtime: true), isFalse);
  });
  test('no question for a session already past its normal limit', () {
    // Already scrolling when bedtime starts: the nudge is due now, so asking "how long?" would contradict it.
    expect(NudgeDecider().shouldAsk(current: s0, inBedtime: true, nowMs: 20 * 60 * 1000, limitSec: 600), isFalse);
    expect(NudgeDecider().shouldAsk(current: s0, inBedtime: true, nowMs: 60 * 1000, limitSec: 600), isTrue);
  });
}
