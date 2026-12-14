import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';

import '../settings/settings.dart';
import '../theme.dart';
import '../tracking/tracked_apps.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Settings? _s;
  Set<String> _installed = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsStore.load();
    final installed = <String>{
      for (final p in kDefaultTrackedApps.keys)
        if (await UsageStats.getAppInfo(p) != null) p,
    };
    if (mounted) setState(() => (_s = s, _installed = installed));
  }

  void _update(void Function(Settings s) change) {
    setState(() => change(_s!));
    SettingsStore.save(_s!);
  }

  String _fmt(int min) => TimeOfDay(hour: min ~/ 60, minute: min % 60).format(context);

  Future<void> _pickTime(bool start) async {
    final b = _s!.bedtime;
    final cur = start ? b.startMin : b.endMin;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60),
    );
    if (t == null) return;
    final m = t.hour * 60 + t.minute;
    _update((s) => s.bedtime = start ? Bedtime(m, b.endMin) : Bedtime(b.startMin, m));
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final time = Theme.of(context).textTheme.titleMedium!.copyWith(fontFeatures: tabular);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _section('Bedtime'),
                ListTile(
                  leading: const Icon(Icons.bedtime_rounded),
                  title: const Text('Starts'),
                  trailing: Text(_fmt(s.bedtime.startMin), style: time),
                  onTap: () => _pickTime(true),
                ),
                ListTile(
                  leading: const Icon(Icons.wb_twilight_rounded),
                  title: const Text('Ends'),
                  trailing: Text(_fmt(s.bedtime.endMin), style: time),
                  onTap: () => _pickTime(false),
                ),
                ListTile(
                  leading: const Icon(Icons.timer_rounded),
                  titleAlignment: ListTileTitleAlignment.top,
                  title: Text('Nudge after ${s.limitMin} min in one app'),
                  subtitle: Slider(
                    padding: const EdgeInsets.symmetric(vertical: 16), // track starts under the title
                    value: s.limitMin.toDouble(),
                    min: 5,
                    max: 60,
                    divisions: 11,
                    label: '${s.limitMin} min',
                    onChanged: (v) => _update((s) => s.limitMin = v.round()),
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.help_outline_rounded),
                  title: const Text('Ask how long first'),
                  subtitle: const Text('When a tracked app opens at bedtime'),
                  value: s.askIntention,
                  onChanged: (on) => _update((s) => s.askIntention = on),
                ),
                _section('Tracked apps'),
                if (_installed.isEmpty)
                  const ListTile(
                    leading: Icon(Icons.apps_rounded),
                    subtitle: Text('None of the supported social apps are installed.'),
                  ),
                for (final p in kDefaultTrackedApps.keys.where(_installed.contains))
                  SwitchListTile(
                    secondary: AppAvatar(kDefaultTrackedApps[p]!),
                    title: Text(kDefaultTrackedApps[p]!),
                    value: s.tracked.contains(p),
                    onChanged: (on) => _update((s) => on ? s.tracked.add(p) : s.tracked.remove(p)),
                  ),
                _section('Testing'),
                SwitchListTile(
                  secondary: const Icon(Icons.fast_forward_rounded),
                  title: const Text('Demo mode'),
                  subtitle: const Text('30-second limit, always counts as bedtime'),
                  value: s.demoMode,
                  onChanged: (on) => _update((s) => s.demoMode = on),
                ),
                if (kDebugMode)
                  ListTile(
                    leading: const Icon(Icons.bug_report_rounded),
                    title: const Text('Debug: raw events & sessions'),
                    onTap: () => Navigator.of(context).pushNamed('/debug'),
                  ),
              ],
            ),
    );
  }
}
