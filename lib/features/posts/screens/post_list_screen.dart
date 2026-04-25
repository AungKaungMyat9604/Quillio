import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/providers/theme_mode_provider.dart';
import '../../../core/utils/quill_text.dart';
import '../../../data/models/post.dart';
import '../../../data/providers/post_detail_provider.dart';
import '../../../data/providers/catalog_providers.dart';
import '../../../data/providers/post_list_filters_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../../settings/screens/help_screen.dart';
import '../../settings/screens/settings_screen.dart';
import 'post_detail_screen.dart';
import 'post_edit_screen.dart';

class PostListScreen extends ConsumerStatefulWidget {
  const PostListScreen({super.key});

  @override
  ConsumerState<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends ConsumerState<PostListScreen> {
  final _searchController = TextEditingController();
  bool _selecting = false;
  final Set<int> _selected = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showShareSheet(PostListItem item) async {
    final post = item.post;
    final caption = buildPostShareText(item);
    final subject =
        (post.title != null && post.title!.isNotEmpty) ? post.title : null;

    final images = await ref.read(postImagesProvider(post.id).future);
    final imageFiles = images.map((e) => XFile(e.imagePath)).toList();
    final captionTrimmed = caption.trim();

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) {
        final hasImages = imageFiles.isNotEmpty;
        final allowCaptionAndImages = hasImages;
        final canCopyCaption = hasImages && captionTrimmed.isNotEmpty;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canCopyCaption)
                ListTile(
                  leading: const Icon(Icons.copy_outlined),
                  title: const Text('Copy caption'),
                  subtitle: const Text(
                    'For apps like Instagram: share images, then paste the caption',
                  ),
                  onTap: () {
                    Navigator.pop(c);
                    Clipboard.setData(ClipboardData(text: captionTrimmed));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Caption copied. Share images, then paste in the other app if needed.',
                        ),
                      ),
                    );
                  },
                ),
              ListTile(
                leading: const Icon(Icons.text_snippet_outlined),
                title: const Text('Caption'),
                subtitle: const Text('Share text only'),
                onTap: () async {
                  Navigator.pop(c);
                  await Share.share(
                    caption.isEmpty ? ' ' : caption,
                    subject: subject,
                  );
                },
              ),
              if (hasImages)
                ListTile(
                  leading: const Icon(Icons.photo_outlined),
                  title: Text(imageFiles.length == 1 ? 'Image' : 'Images'),
                  subtitle: const Text('Share files only'),
                  onTap: () async {
                    Navigator.pop(c);
                    await Share.shareXFiles(imageFiles, subject: subject);
                  },
                ),
              if (allowCaptionAndImages)
                ListTile(
                  leading: const Icon(Icons.send_outlined),
                  title: const Text('Caption + images'),
                  subtitle: Text(
                    imageFiles.length > 1
                        ? 'Best for Facebook; some apps (e.g. Instagram) may only get photos'
                        : 'Best for Facebook and similar apps; Instagram may ignore text with images',
                  ),
                  onTap: () async {
                    Navigator.pop(c);
                    await Share.shareXFiles(
                      imageFiles,
                      subject: subject,
                      text: caption.isEmpty ? ' ' : caption,
                    );
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete posts'),
        content: Text('Delete ${_selected.length} post(s)?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(postRepositoryProvider).deletePosts(_selected);
    if (mounted) {
      setState(() {
        _selected.clear();
        _selecting = false;
      });
      ref.invalidate(postsListProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final postsAsync = ref.watch(postsListProvider);
    final filters = ref.watch(postListFiltersProvider);
    final categoriesAsync = ref.watch(categoriesListProvider);
    final tagsAsync = ref.watch(tagsListProvider);

    return Scaffold(
      key: const Key('quillio_home'),
      appBar: AppBar(
        title: Text(_selecting ? '${_selected.length} selected' : 'Quillio'),
        leading: _selecting
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  _selecting = false;
                  _selected.clear();
                }),
              )
            : null,
        actions: [
          if (_selecting)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteSelected,
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Settings',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (c) => const SettingsScreen(),
                  ),
                ).then((_) {
                  if (context.mounted) {
                    ref.invalidate(categoriesListProvider);
                    ref.invalidate(tagsListProvider);
                    ref.invalidate(postsListProvider);
                  }
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: 'Help',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (c) => const HelpScreen(),
                  ),
                );
              },
            ),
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search title, body, tags, category…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) =>
                  ref.read(postListFiltersProvider.notifier).setSearch(v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: categoriesAsync.when(
                    data: (cats) => DropdownButtonFormField<int?>(
                      value: filters.categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('All')),
                        ...cats.map(
                          (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                        ),
                      ],
                      onChanged: (v) {
                        ref.read(postListFiltersProvider.notifier).setCategoryId(v);
                      },
                    ),
                    loading: () => const SizedBox(height: 48),
                    error: (e, _) => Text('$e'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: tagsAsync.when(
                    data: (tags) => DropdownButtonFormField<int?>(
                      value: filters.tagId,
                      decoration: const InputDecoration(
                        labelText: 'Tag',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('All')),
                        ...tags.map(
                          (t) => DropdownMenuItem(value: t.id, child: Text(t.name)),
                        ),
                      ],
                      onChanged: (v) {
                        ref.read(postListFiltersProvider.notifier).setTagId(v);
                      },
                    ),
                    loading: () => const SizedBox(height: 48),
                    error: (e, _) => Text('$e'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: postsAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  final q = filters.search.trim();
                  return Center(
                    child: Text(
                      q.isNotEmpty
                          ? 'No matching posts'
                          : 'No posts yet',
                      style: TextStyle(color: Theme.of(context).colorScheme.outline),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final p = item.post;
                    final id = p.id;
                    final selected = _selected.contains(id);
                    final sub = <String>[];
                    if (item.category != null) {
                      sub.add(item.category!.name);
                    }
                    if (item.tags.isNotEmpty) {
                      sub.add(item.tags.map((e) => e.name).join(', '));
                    }
                    final subText = sub.isEmpty ? null : sub.join(' · ');
                    final firstImagePath = item.firstImagePath;
                    final tile = Card(
                      child: ListTile(
                        titleAlignment: ListTileTitleAlignment.center,
                        onTap: () {
                          if (_selecting) {
                            setState(() {
                              if (selected) {
                                _selected.remove(id);
                              } else {
                                _selected.add(id);
                              }
                            });
                          } else {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute<void>(
                                    builder: (c) => PostDetailScreen(postId: id),
                                  ),
                                )
                                .then((_) {
                                  if (context.mounted) {
                                    ref.invalidate(postsListProvider);
                                  }
                                });
                          }
                        },
                        onLongPress: () {
                          setState(() {
                            _selecting = true;
                            if (selected) {
                              _selected.remove(id);
                            } else {
                              _selected.add(id);
                            }
                          });
                        },
                        leading: _selecting
                            ? Checkbox(
                                value: selected,
                                onChanged: (v) {
                                  setState(() {
                                    if (v == true) {
                                      _selected.add(id);
                                    } else {
                                      _selected.remove(id);
                                    }
                                  });
                                },
                              )
                            : (firstImagePath == null
                                ? null
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(firstImagePath),
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder: (ctx, e, st) => Container(
                                        width: 56,
                                        height: 56,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerHighest,
                                        alignment: Alignment.center,
                                        child: const Icon(Icons.broken_image_outlined),
                                      ),
                                    ),
                                  )),
                        title: Row(
                          children: [
                            if (p.pinned) ...[
                              const Icon(Icons.push_pin, size: 18),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                p.title?.isNotEmpty == true ? p.title! : '(No title)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (subText != null)
                              Text(
                                subText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            Text(
                              DateFormat.yMMMd().add_jm().format(p.updatedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        isThreeLine: subText != null,
                        trailing: _selecting
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.share_outlined),
                                tooltip: 'Share',
                                onPressed: () async {
                                  await _showShareSheet(item);
                                },
                              ),
                      ),
                    );

                    if (_selecting) return tile;
                    return Dismissible(
                      key: ValueKey('post-$id'),
                      direction: DismissDirection.horizontal,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: Row(
                          children: [
                            const Icon(Icons.push_pin_outlined),
                            const SizedBox(width: 8),
                            Text(p.pinned ? 'Unpin' : 'Pin'),
                          ],
                        ),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('Delete'),
                            SizedBox(width: 8),
                            Icon(Icons.delete_outline),
                          ],
                        ),
                      ),
                      confirmDismiss: (dir) async {
                        if (dir == DismissDirection.startToEnd) {
                          await ref
                              .read(postRepositoryProvider)
                              .setPinned(postId: id, pinned: !p.pinned);
                          ref.invalidate(postsListProvider);
                          return false;
                        }
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('Delete post'),
                            content: Text(
                              'Delete "${p.title?.isNotEmpty == true ? p.title : 'this post'}"?',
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
                        if (ok != true) return false;
                        await ref.read(postRepositoryProvider).deletePost(id);
                        ref.invalidate(postsListProvider);
                        return true;
                      },
                      child: tile,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: _selecting
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(
                  MaterialPageRoute<bool?>(
                    builder: (c) => const PostEditScreen(),
                  ),
                )
                    .then((saved) {
                  if (saved == true && context.mounted) {
                    ref.invalidate(postsListProvider);
                    ref.invalidate(categoriesListProvider);
                    ref.invalidate(tagsListProvider);
                  }
                });
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
