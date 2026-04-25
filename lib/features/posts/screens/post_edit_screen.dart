import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/image_storage.dart';
import '../../../core/utils/quill_text.dart';
import '../../../data/models/post.dart';
import '../../../data/providers/catalog_providers.dart';
import '../../../data/providers/repository_providers.dart';

class PostEditScreen extends ConsumerStatefulWidget {
  const PostEditScreen({super.key, this.postId});

  final int? postId;

  @override
  ConsumerState<PostEditScreen> createState() => _PostEditScreenState();
}

class _PostEditScreenState extends ConsumerState<PostEditScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _picker = ImagePicker();

  bool _loading = true;
  String? _error;

  int? _categoryId;
  final Set<int> _tagIds = {};
  final List<String> _newImagePaths = [];
  final List<PostImage> _existingImages = [];
  final List<int> _removedImageIds = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_init);
  }

  Future<void> _init() async {
    final id = widget.postId;
    if (id == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final repo = ref.read(postRepositoryProvider);
      final item = await repo.getPostWithDetails(id);
      if (!mounted) return;
      if (item == null) {
        setState(() {
          _error = 'Post not found';
          _loading = false;
        });
        return;
      }
      _title.text = item.post.title ?? '';
      _body.text = normalizeContentToPlainText(item.post.content);
      _categoryId = item.post.categoryId;
      _tagIds.addAll(item.tags.map((e) => e.id));
      _existingImages.addAll(await repo.getImagesForPost(id));
      setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final picked = await _picker.pickMultiImage();
      if (picked.isEmpty || !mounted) return;
      final copied = <String>[];
      for (final x in picked) {
        copied.add(await ImageStorage.copyPickedFile(x.path));
      }
      if (!mounted) return;
      setState(() => _newImagePaths.addAll(copied));
      return;
    }

    final x = await _picker.pickImage(source: source);
    if (x == null || !mounted) return;
    final path = await ImageStorage.copyPickedFile(x.path);
    setState(() => _newImagePaths.add(path));
  }

  Future<void> _save() async {
    final repo = ref.read(postRepositoryProvider);
    final tagIdList = _tagIds.toList();

    try {
      if (widget.postId == null) {
        await repo.createPost(
          title: _title.text,
          contentJson: _body.text,
          categoryId: _categoryId,
          tagIds: tagIdList,
          newImagePaths: List.from(_newImagePaths),
        );
      } else {
        await repo.updatePost(
          id: widget.postId!,
          title: _title.text,
          contentJson: _body.text,
          categoryId: _categoryId,
          tagIds: tagIdList,
          newImagePaths: List.from(_newImagePaths),
          removedImageIds: List.from(_removedImageIds),
        );
      }
      if (mounted) {
        ref.invalidate(categoriesListProvider);
        ref.invalidate(tagsListProvider);
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error!)),
      );
    }
    final screenH = MediaQuery.sizeOf(context).height;
    final editorH = (screenH * 0.38).clamp(280.0, 480.0);

    final categories = ref.watch(categoriesListProvider);
    final tags = ref.watch(tagsListProvider);

    final imageCells = <({String path, int? imageId})>[];
    for (final e in _existingImages) {
      if (_removedImageIds.contains(e.id)) continue;
      imageCells.add((path: e.imagePath, imageId: e.id));
    }
    for (final path in _newImagePaths) {
      imageCells.add((path: path, imageId: null));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.postId == null ? 'New post' : 'Edit post'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: editorH,
                  child: TextField(
                    controller: _body,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      labelText: 'Body',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                      isDense: true,
                      hintText: 'Write your message…',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                categories.when(
                  data: (cats) {
                    return Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int?>(
                            value: _categoryId,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('None'),
                              ),
                              ...cats.map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ),
                              ),
                            ],
                            onChanged: (v) => setState(() => _categoryId = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          icon: const Icon(Icons.add),
                          onPressed: () => _addCategoryDialog(context, ref),
                          tooltip: 'Add category',
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => Text('$e'),
                ),
                const SizedBox(height: 8),
                tags.when(
                  data: (all) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tags',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (all.isEmpty)
                          Text(
                            'No tags yet',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            ActionChip(
                              avatar: const Icon(Icons.add, size: 18),
                              label: const Text('Add'),
                              onPressed: () => _addTagDialog(context, ref),
                            ),
                            ...all.map(
                              (t) => FilterChip(
                                label: Text(t.name),
                                selected: _tagIds.contains(t.id),
                                onSelected: (sel) {
                                  setState(() {
                                    if (sel) {
                                      _tagIds.add(t.id);
                                    } else {
                                      _tagIds.remove(t.id);
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => Text('$e'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('Images', style: Theme.of(context).textTheme.titleSmall),
                    if (imageCells.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(${imageCells.length})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _pickImage(ImageSource.camera),
                      child: const Icon(Icons.camera_alt),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      child: const Icon(Icons.photo_library_outlined),
                    ),
                  ],
                ),
                if (imageCells.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.95,
                    children: imageCells
                        .map(
                          (c) => Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(c.path),
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, e, s) => ColoredBox(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .errorContainer
                                        .withValues(alpha: 0.3),
                                    child: const Center(
                                      child: Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Material(
                                  color: Colors.black54,
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    style: IconButton.styleFrom(
                                      padding: const EdgeInsets.all(4),
                                      minimumSize: const Size(32, 32),
                                    ),
                                    icon: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (c.imageId != null) {
                                          _removedImageIds.add(c.imageId!);
                                        } else {
                                          _newImagePaths.remove(c.path);
                                          ImageStorage.deleteFileIfExists(
                                            c.path,
                                          );
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addTagDialog(BuildContext context, WidgetRef r) async {
    final t = TextEditingController();
    try {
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
      if (name == null || !context.mounted) return;
      late int newId;
      try {
        newId = await r.read(tagRepositoryProvider).getOrCreateByName(name);
      } on Object catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not add tag: $e')),
          );
        }
        return;
      }
      r.invalidate(tagsListProvider);
      if (context.mounted) {
        setState(() {
          _tagIds.add(newId);
        });
      }
    } finally {
      t.dispose();
    }
  }

  Future<void> _addCategoryDialog(BuildContext context, WidgetRef r) async {
    final t = TextEditingController();
    try {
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
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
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
      if (name == null || !context.mounted) return;
      late int newId;
      try {
        newId = await r.read(categoryRepositoryProvider).insert(name);
      } on Object catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not add category: $e')),
          );
        }
        return;
      }
      r.invalidate(categoriesListProvider);
      if (context.mounted) {
        setState(() => _categoryId = newId);
      }
    } finally {
      t.dispose();
    }
  }
}
