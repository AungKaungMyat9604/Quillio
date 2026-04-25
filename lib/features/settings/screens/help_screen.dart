import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/theme_mode_provider.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help'),
        actions: [
          IconButton(
            icon: Icon(
              switch (themeMode) {
                ThemeMode.light => Icons.light_mode_outlined,
                ThemeMode.dark => Icons.dark_mode_outlined,
                ThemeMode.system => Icons.brightness_auto_outlined,
              },
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            tooltip: switch (themeMode) {
              ThemeMode.light => 'Theme: Light',
              ThemeMode.dark => 'Theme: Dark',
              ThemeMode.system => 'Theme: System',
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionHeader(context, 'About Quillio'),
          _bodyText(
            'Quillio is a simple notes app. Your posts are saved on your phone, so it works even without internet.',
          ),
          _sectionHeader(context, 'Create and edit posts'),
          _bodyText(
            'Tap the + button to create a new post. Add a title (optional), write your text, and tap ✓ to save.',
          ),
          _sectionHeader(context, 'View a post'),
          _bodyText('Tap any post in the list to open it.'),
          _sectionHeader(context, 'Search and filters'),
          _bodyText(
            'Use the search bar to find posts. You can also filter by Category and Tag.',
          ),
          _sectionHeader(context, 'Select and delete multiple'),
          _bodyText(
            'Long-press a post to start selecting. Then tap more posts and press the trash icon to delete.',
          ),
          _sectionHeader(context, 'Swipe actions (Pin and delete)'),
          _bodyText(
            'On the home list, swipe a post right to Pin/Unpin. Swipe left to delete.',
          ),
          _sectionHeader(context, 'Theme'),
          _bodyText(
            'Tap the theme button in the top bar to switch Light / Dark / System theme.',
          ),
          _sectionHeader(context, 'Settings: categories and tags'),
          _bodyText(
            'Open Settings to add, rename, or delete Categories and Tags.',
          ),
          _sectionHeader(context, 'Share'),
          _bodyText(
            'Tap the share icon on a post to share text, images, or both.',
          ),
        ],
      ),
    );
  }
}

Widget _sectionHeader(BuildContext context, String t) {
  return Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      t,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    ),
  );
}

Widget _bodyText(String t) {
  return Text(t, style: const TextStyle(height: 1.45));
}
