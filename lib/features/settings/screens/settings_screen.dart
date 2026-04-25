import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/category.dart';
import '../../../data/models/tag.dart';
import '../../../core/providers/theme_mode_provider.dart';
import '../../../data/providers/catalog_providers.dart';
import '../../../data/providers/post_list_filters_provider.dart';
import '../../../data/providers/repository_providers.dart';
import 'help_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Categories'),
              Tab(text: 'Tags'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (c) => const HelpScreen(),
                  ),
                );
              },
              tooltip: 'Help',
            ),
            IconButton(
              icon: Icon(
                switch (themeMode) {
                  ThemeMode.light => Icons.light_mode_outlined,
                  ThemeMode.dark => Icons.dark_mode_outlined,
                  ThemeMode.system => Icons.brightness_auto_outlined,
                },
              ),
              tooltip: switch (themeMode) {
                ThemeMode.light => 'Theme: Light',
                ThemeMode.dark => 'Theme: Dark',
                ThemeMode.system => 'Theme: System',
              },
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _CategoryManagerTab(
              onChanged: () {
                ref.invalidate(categoriesListProvider);
                ref.invalidate(postsListProvider);
              },
            ),
            _TagManagerTab(
              onChanged: () {
                ref.invalidate(tagsListProvider);
                ref.invalidate(postsListProvider);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryManagerTab extends ConsumerStatefulWidget {
  const _CategoryManagerTab({required this.onChanged});

  final VoidCallback onChanged;

  @override
  ConsumerState<_CategoryManagerTab> createState() =>
      _CategoryManagerTabState();
}

class _CategoryManagerTabState extends ConsumerState<_CategoryManagerTab> {
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(categoriesListProvider);
    return async.when(
      data: (list) {
        return Stack(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (c, i) {
                final cat = list[i];
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: 96,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(context, cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _remove(context, cat),
                          ),
                        ],
                      ),
                    ),
                    title: Text(cat.name),
                  ),
                );
              },
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                onPressed: () => _add(context),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('$e')),
    );
  }

  Future<void> _add(BuildContext context) async {
    final t = TextEditingController();
    final name = await showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New category'),
        content: TextField(
          controller: t,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final s = t.text.trim();
              if (s.isEmpty) return;
              Navigator.pop(c, s);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    t.dispose();
    if (name == null || !context.mounted) return;
    try {
      await ref.read(categoryRepositoryProvider).insert(name);
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add: $e')),
        );
      }
    }
  }

  Future<void> _edit(BuildContext context, Category cat) async {
    final t = TextEditingController(text: cat.name);
    final name = await showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Rename category'),
        content: TextField(
          controller: t,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final s = t.text.trim();
              if (s.isEmpty) return;
              Navigator.pop(c, s);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    t.dispose();
    if (name == null || !context.mounted) return;
    try {
      await ref.read(categoryRepositoryProvider).update(cat.id, name);
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update: $e')),
        );
      }
    }
  }

  Future<void> _remove(BuildContext context, Category cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete category'),
        content: Text(
          'Delete "${cat.name}"? Posts that use it will have no category.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(categoryRepositoryProvider).delete(cat.id);
      final current = ref.read(postListFiltersProvider).categoryId;
      if (current == cat.id) {
        ref.read(postListFiltersProvider.notifier).setCategoryId(null);
      }
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete: $e')),
        );
      }
    }
  }
}

class _TagManagerTab extends ConsumerStatefulWidget {
  const _TagManagerTab({required this.onChanged});

  final VoidCallback onChanged;

  @override
  ConsumerState<_TagManagerTab> createState() => _TagManagerTabState();
}

class _TagManagerTabState extends ConsumerState<_TagManagerTab> {
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(tagsListProvider);
    return async.when(
      data: (list) {
        return Stack(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (c, i) {
                final tag = list[i];
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: 96,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(context, tag),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _remove(context, tag),
                          ),
                        ],
                      ),
                    ),
                    title: Text(tag.name),
                  ),
                );
              },
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                onPressed: () => _add(context),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('$e')),
    );
  }

  Future<void> _add(BuildContext context) async {
    final t = TextEditingController();
    final name = await showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New tag'),
        content: TextField(
          controller: t,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final s = t.text.trim();
              if (s.isEmpty) return;
              Navigator.pop(c, s);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    t.dispose();
    if (name == null || !context.mounted) return;
    try {
      await ref.read(tagRepositoryProvider).getOrCreateByName(name);
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add: $e')),
        );
      }
    }
  }

  Future<void> _edit(BuildContext context, Tag tag) async {
    final t = TextEditingController(text: tag.name);
    final name = await showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Rename tag'),
        content: TextField(
          controller: t,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final s = t.text.trim();
              if (s.isEmpty) return;
              Navigator.pop(c, s);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    t.dispose();
    if (name == null || !context.mounted) return;
    try {
      await ref.read(tagRepositoryProvider).update(tag.id, name);
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update: $e')),
        );
      }
    }
  }

  Future<void> _remove(BuildContext context, Tag tag) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete tag'),
        content: Text(
          'Delete "${tag.name}"? It will be removed from any messages that use it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(tagRepositoryProvider).delete(tag.id);
      final current = ref.read(postListFiltersProvider).tagId;
      if (current == tag.id) {
        ref.read(postListFiltersProvider.notifier).setTagId(null);
      }
      widget.onChanged();
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete: $e')),
        );
      }
    }
  }
}
