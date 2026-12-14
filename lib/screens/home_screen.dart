import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../cappy.dart';
import '../permissions.dart';
import '../reports/report_math.dart';
import '../settings/settings.dart';
import '../theme.dart';
import '../tracking/session.dart';
import '../tracking/usage_repository.dart';
import '../widgets.dart';

String fmtDuration(int sec) {
  final h = sec ~/ 3600, m = (sec % 3600) ~/ 60;
  return h > 0 ? '${h}h ${m}m' : '${m}m';
}

class _Report {
  final List<int> week, weekNight; // seconds per day, oldest first, today last
  final List<MapEntry<String, int>> top;
  final List<Session> lastNight; // clipped to last night's bedtime window
  final int bedStart, bedEnd, afterBedtime;
  final PermissionState perms;
  final bool gap;
  const _Report(
    this.week,
    this.weekNight,
    this.top,
    this.lastNight,
    this.bedStart,
    this.bedEnd,
    this.afterBedtime,
    this.perms,
    this.gap,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  _Report? _r;
  Object? _error;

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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final perms = await checkPermissions();
      final settings = await SettingsStore.load();
      final repo = await UsageRepository.open();
      // Without usage access, show what's already stored.
      final gap = perms.usage ? (await repo.sync(settings.tracked)).possibleGap : false;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final first = DateTime(today.year, today.month, today.day - 6);
      final sessions = await repo.sessionsBetween(first.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
      final todays = await repo.sessionsBetween(today.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
      final (bedStart, bedEnd) = bedtimeWindowFor(DateTime(today.year, today.month, today.day - 1), settings.bedtime);
      // Clip so a session from before midnight doesn't make top apps exceed today's total.
      final todayClipped = clipSessions(todays, today.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
      final r = _Report(
        secondsPerDay(sessions, first, 7),
        bedtimeSecondsPerDay(sessions, first, 7, settings.bedtime),
        topApps(todayClipped),
        clipSessions(sessions, bedStart, bedEnd),
        bedStart,
        bedEnd,
        secondsInWindow(sessions, bedStart, bedEnd),
        perms,
        gap,
      );
      if (mounted) setState(() => (_r = r, _error = null));
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String _clock(int ms) => TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(ms)).format(context);

  Widget _alert(IconData icon, String text, {String? action, VoidCallback? onTap}) {
    final s = Theme.of(context).colorScheme;
    return Card(
      color: s.errorContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: s.error),
      ),
      child: ListTile(
        leading: Icon(icon, color: s.error),
        title: Text(text, style: TextStyle(color: s.onErrorContainer)),
        trailing: action == null
            ? null
            : TextButton(
                style: TextButton.styleFrom(foregroundColor: s.error),
                onPressed: onTap,
                child: Text(action),
              ),
      ),
    );
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _headline(_Report r) {
    final t = Theme.of(context).textTheme, s = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: fmtDuration(r.week.last),
                      style: t.displayLarge!.copyWith(color: s.onSurface, fontWeight: FontWeight.w300, fontFeatures: tabular),
                    ),
                    TextSpan(
                      text: ' today',
                      style: t.headlineSmall!.copyWith(color: s.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
            // Asleep, the same every day, whatever the numbers say.
            const Cappy(CappyPose.sleep, size: 116),
          ],
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: fmtDuration(r.afterBedtime),
                style: t.titleLarge!.copyWith(color: s.primary, fontFeatures: tabular),
              ),
              TextSpan(
                text: ' after bedtime last night',
                style: t.titleMedium!.copyWith(color: s.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _lastNight(_Report r) {
    final t = Theme.of(context).textTheme, s = Theme.of(context).colorScheme;
    final span = r.bedEnd - r.bedStart;
    final tick = t.labelMedium!.copyWith(color: s.outline, fontFeatures: tabular);
    final longest = r.lastNight.isEmpty ? null : r.lastNight.reduce((a, b) => a.durationSec >= b.durationSec ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bedtime_rounded, size: 20, color: s.onSurfaceVariant),
                const SizedBox(width: 8),
                Text('Last night', style: t.titleMedium),
                const Spacer(),
                if (span > 0)
                  Text(
                    '${_clock(r.bedStart)} – ${_clock(r.bedEnd)}',
                    style: t.bodyMedium!.copyWith(color: s.onSurfaceVariant, fontFeatures: tabular),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (span == 0)
              Text(
                'Bedtime is off. Set a start and end time in Settings.',
                style: t.bodyMedium!.copyWith(color: s.onSurfaceVariant),
              )
            else ...[
              Semantics(
                label: '${r.lastNight.length} sessions after bedtime, ${fmtDuration(r.afterBedtime)} in total',
                child: Blinds(
                  bands: [
                    for (final x in r.lastNight) ((x.startMs - r.bedStart) / span, (x.endMs - r.bedStart) / span),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_clock(r.bedStart), style: tick),
                    Text(_clock(r.bedStart + span ~/ 2), style: tick),
                    Text(_clock(r.bedEnd), style: tick),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                longest == null
                    ? 'Quiet night: no scrolling after bedtime.'
                    : 'Longest: ${longest.appName}, ${_clock(longest.startMs)} – ${_clock(longest.endMs)}',
                style: t.bodyMedium!.copyWith(color: s.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _appRow(MapEntry<String, int> e, int most) {
    final t = Theme.of(context).textTheme, s = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          AppAvatar(e.key),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(e.key, style: t.bodyLarge)),
                    Text(
                      fmtDuration(e.value),
                      style: t.bodyLarge!.copyWith(color: s.onSurfaceVariant, fontFeatures: tabular),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: e.value / max(1, most),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                    color: s.primary,
                    backgroundColor: s.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _swatch(Color c, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );

  Widget _chart(_Report r) {
    final t = Theme.of(context).textTheme, s = Theme.of(context).colorScheme;
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    String day(int i) => days[DateTime(now.year, now.month, now.day - 6 + i).weekday - 1];
    final pastNight = Color.lerp(s.primary, s.surface, .25)!; // earlier days step down; today burns brightest
    // Whole-minute axis with a 10-minute floor, so a quiet week doesn't scale up to fractions.
    final top = max(10, (r.week.reduce(max) / 600).ceil() * 10).toDouble();
    return Semantics(
      label:
          'Last 7 days: ${[for (var i = 0; i < 7; i++) '${day(i)} ${fmtDuration(r.week[i])}, ${fmtDuration(r.weekNight[i])} after bedtime'].join('; ')}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: top,
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(enabled: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: top / 2,
                getDrawingHorizontalLine: (_) => FlLine(color: s.outlineVariant, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: top / 2,
                    getTitlesWidget: (v, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        '${v.round()}',
                        style: t.labelSmall!.copyWith(color: s.outline, fontFeatures: tabular),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, meta) {
                      final today = v.toInt() == 6;
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          day(v.toInt())[0],
                          style: t.labelMedium!.copyWith(
                            color: today ? s.onSurface : s.outline,
                            fontWeight: today ? FontWeight.w700 : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < 7; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: r.week[i] / 60,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        rodStackItems: [
                          BarChartRodStackItem(0, (r.week[i] - r.weekNight[i]) / 60, s.secondary),
                          BarChartRodStackItem(
                            (r.week[i] - r.weekNight[i]) / 60,
                            r.week[i] / 60,
                            i == 6 ? s.primary : pastNight,
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('DoomTrack'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () async {
              await Navigator.of(context).pushNamed('/settings');
              _refresh();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (_error != null) _alert(Icons.error_outline_rounded, 'Could not load usage: $_error'),
            if (r == null && _error == null)
              const Padding(
                padding: EdgeInsets.only(top: 160),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (r != null) ...[
              if (!r.perms.usage)
                _alert(
                  Icons.visibility_off_rounded,
                  "DoomTrack can't see app usage.",
                  action: 'Open settings',
                  onTap: requestUsage,
                ),
              if (!r.perms.notifications)
                _alert(
                  Icons.notifications_off_rounded,
                  'Nudges are off because notifications are blocked.',
                  action: 'Allow',
                  onTap: requestNotifications,
                ),
              if (!r.perms.battery)
                _alert(
                  Icons.battery_alert_rounded,
                  'Nudges may be unreliable on this phone.',
                  action: 'Fix',
                  onTap: requestBattery,
                ),
              if (r.gap) _alert(Icons.history_rounded, 'Some older data is unavailable.'),
              const SizedBox(height: 12),
              _headline(r),
              const SizedBox(height: 20),
              _lastNight(r),
              _heading('Top apps today'),
              if (r.top.isEmpty)
                Text(
                  'No social app use yet today.',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: s.onSurfaceVariant),
                ),
              for (final e in r.top) _appRow(e, r.top.first.value),
              _heading('Last 7 days, in minutes'),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [_swatch(s.primary, 'After bedtime'), _swatch(s.secondary, 'Rest of the day')],
              ),
              const SizedBox(height: 16),
              _chart(r),
            ],
          ],
        ),
      ),
    );
  }
}
