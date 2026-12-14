import '../tracking/session.dart';

/// Decides when to ask how long and when to nudge: each at most once per session, during bedtime.
class NudgeDecider {
  String? _nudgedKey, _askedKey;

  static String keyOf(Session s) => '${s.package}@${s.startMs}';

  bool shouldNudge({required Session? current, required int nowMs, required int limitSec, required bool inBedtime}) {
    if (current == null || !inBedtime) return false;
    final key = keyOf(current);
    if (key == _nudgedKey || nowMs - current.startMs <= limitSec * 1000) return false;
    _nudgedKey = key;
    return true;
  }

  bool shouldAsk({required Session? current, required bool inBedtime}) {
    if (current == null || !inBedtime) return false;
    final key = keyOf(current);
    if (key == _askedKey) return false;
    _askedKey = key;
    return true;
  }
}
