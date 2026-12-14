import 'package:flutter/material.dart';

import '../cappy.dart';
import '../theme.dart';

const _activities = [
  (Icons.self_improvement_rounded, 'Stretch', 'Loosen your neck and shoulders for two minutes.'),
  (Icons.edit_note_rounded, 'Journal', 'Write down three things from today.'),
  (Icons.menu_book_rounded, 'Read', 'A few pages of a paper book.'),
  (Icons.local_drink_rounded, 'Drink water', 'Get a glass of water away from your phone.'),
  (Icons.alarm_rounded, 'Set an alarm and sleep', 'Put your phone across the room.'),
];

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Try one of these instead')),
    body: ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        const Center(child: Cappy(CappyPose.read, size: 160)),
        for (final (icon, title, hint) in _activities)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            leading: Icon(icon),
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(hint),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: SizedBox(
            height: 52,
            child: FilledButton(
              style: inkButton(Theme.of(context).colorScheme),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ),
        ),
      ],
    ),
  );
}
