import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_mode_provider.dart';

/// Browsers have no [path_provider] / plugin channel for
/// [getApplicationDocumentsDirectory] in this project’s setup, and
/// [package:sqflite] is not configured for the web target.
class WebUnsupportedScreen extends ConsumerWidget {
  const WebUnsupportedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quillio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            tooltip: 'Toggle theme',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Web is not supported for offline data',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'This app uses local SQLite and file paths. Browsers do not load '
                  'those plugins, which led to the MissingPluginException. Run on '
                  'Android, iOS, or desktop (e.g. macOS/Windows) instead of Chrome.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Example',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  'flutter devices\n'
                  'flutter run -d <your_phone_or_simulator>\n'
                  'flutter run -d macos',
                  style: TextStyle(fontFamily: 'ui-monospace'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
