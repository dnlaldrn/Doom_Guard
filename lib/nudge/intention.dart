import 'package:shared_preferences/shared_preferences.dart';

/// How long the person said they'd stay in one bedtime session, from the "How long do you plan to stay?"
/// question. It travels from the notification's action handler to the watcher isolate through
/// SharedPreferences, as `"<sessionKey>|<minutes>"`.
class Intention {
  final String sessionKey;
  final int minutes;
  const Intention(this.sessionKey, this.minutes);

  static Intention? parse(String? s) {
    if (s == null) return null;
    final i = s.lastIndexOf('|');
    if (i <= 0) return null;
    final minutes = int.tryParse(s.substring(i + 1));
    return minutes == null || minutes <= 0 ? null : Intention(s.substring(0, i), minutes);
  }

  @override
  String toString() => '$sessionKey|$minutes';

  @override
  bool operator ==(Object other) => other is Intention && other.sessionKey == sessionKey && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(sessionKey, minutes);
}

/// The chosen limit applies only to the session it was chosen for; any other session keeps [fallbackSec].
int limitFor(String sessionKey, Intention? intention, int fallbackSec) =>
    intention != null && intention.sessionKey == sessionKey ? intention.minutes * 60 : fallbackSec;

const _key = 'intention';

Future<void> saveIntention(Intention i) async => (await SharedPreferences.getInstance()).setString(_key, i.toString());

Future<Intention?> loadIntention() async {
  final p = await SharedPreferences.getInstance();
  await p.reload(); // written by the notification's action handler, in another isolate
  return Intention.parse(p.getString(_key));
}
