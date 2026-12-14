import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../nudge/bedtime_watcher.dart';
import '../permissions.dart';
import '../cappy.dart';
import '../theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with WidgetsBindingObserver {
  PermissionState _p = const PermissionState(false, false, false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Permissions are granted in system Settings; re-check when the user comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final p = await checkPermissions();
    if (mounted) setState(() => _p = p);
  }

  Future<void> _continue() async {
    await (await SharedPreferences.getInstance()).setBool('onboarded', true);
    await startWatcher();
    if (mounted) Navigator.of(context).pushReplacementNamed('/home');
  }

  Widget _row(IconData icon, String title, String why, bool granted, Future<void> Function() grant) {
    final s = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      titleAlignment: ListTileTitleAlignment.top,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(why),
      trailing: granted
          ? Icon(Icons.check_circle_rounded, color: s.onSurfaceVariant, size: 28, semanticLabel: 'Granted')
          : FilledButton.tonal(
              onPressed: () async {
                await grant();
                await _refresh();
              },
              child: const Text('Grant'),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme, s = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
          children: [
            // Cappy waves hello; the -14 lines the drawn body up with the text below.
            Align(
              alignment: Alignment.centerLeft,
              child: Transform.translate(offset: const Offset(-14, 0), child: const Cappy(CappyPose.wave, size: 168)),
            ),
            const SizedBox(height: 4),
            Text('Welcome to DoomTrack', style: t.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'DoomTrack keeps everything on this phone. It only stores which social apps you used and for how long.',
              style: t.bodyLarge!.copyWith(color: s.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  _row(
                    Icons.query_stats_rounded,
                    'Usage access',
                    'To see how long you spend in social apps. Find DoomTrack in the list and turn it on.',
                    _p.usage,
                    requestUsage,
                  ),
                  const Divider(height: 1, indent: 56),
                  _row(
                    Icons.notifications_active_rounded,
                    'Notifications',
                    'To send you a gentle nudge at bedtime.',
                    _p.notifications,
                    requestNotifications,
                  ),
                  const Divider(height: 1, indent: 56),
                  _row(
                    Icons.battery_saver_rounded,
                    'Battery (optional)',
                    'Stops your phone from closing DoomTrack in the background, so nudges arrive on time.',
                    _p.battery,
                    requestBattery,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(
                style: inkButton(s),
                // Only usage access is required: Android stops showing the notification prompt after
                // two denials, and the home screen already shows a banner when nudges are off.
                onPressed: _p.usage ? _continue : null,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
