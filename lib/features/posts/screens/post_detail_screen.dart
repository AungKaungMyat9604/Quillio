import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/quill_text.dart';
import '../../../data/models/post.dart';
import '../../../data/providers/post_detail_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../widgets/fullscreen_image_gallery.dart';
import 'post_edit_screen.dart';

class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final int postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postDetailProvider(postId));
    final imagesAsync = ref.watch(postImagesProvider(postId));

    return postAsync.when(
      data: (item) {
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Post not found')),
          );
        }
        return _PostDetailBody(
          item: item,
          imagesAsync: imagesAsync,
          onDelete: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Delete post'),
                content: const Text('This cannot be undone.'),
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
            if (ok == true && context.mounted) {
              await ref.read(postRepositoryProvider).deletePost(postId);
              if (context.mounted) {
                ref.invalidate(postDetailProvider(postId));
                Navigator.of(context).pop();
              }
            }
          },
          onEdit: () {
            Navigator.of(context)
                .push(
              MaterialPageRoute<bool?>(
                builder: (c) => PostEditScreen(postId: postId),
              ),
            )
                .then((saved) {
              if (saved == true) {
                ref.invalidate(postDetailProvider(postId));
                ref.invalidate(postImagesProvider(postId));
              }
            });
          },
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$e')),
      ),
    );
  }
}

class _PostDetailBody extends ConsumerStatefulWidget {
  const _PostDetailBody({
    required this.item,
    required this.imagesAsync,
    required this.onDelete,
    required this.onEdit,
  });

  final PostListItem item;
  final AsyncValue<List<PostImage>> imagesAsync;
  final Future<void> Function() onDelete;
  final void Function() onEdit;

  @override
  ConsumerState<_PostDetailBody> createState() => _PostDetailBodyState();
}

class _PostDetailBodyState extends ConsumerState<_PostDetailBody> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.item.post;
    final caption = buildPostShareText(widget.item);
    final subject = (post.title != null && post.title!.isNotEmpty)
        ? post.title
        : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _showShareSheet(
              caption: caption.isEmpty ? ' ' : caption,
              subject: subject,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: widget.onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: widget.onDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (post.title != null && post.title!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                post.title!,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          if (widget.item.category != null)
            Chip(label: Text(widget.item.category!.name)),
          if (widget.item.tags.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: widget.item.tags
                  .map(
                    (t) => Chip(
                      label: Text(t.name),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          SelectableText(
            normalizeContentToPlainText(post.content).trim(),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          widget.imagesAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Images', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (c, i) {
                        final path = list[i].imagePath;
                        final allPaths = list.map((e) => e.imagePath).toList();
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (ctx) => FullscreenImageGalleryPage(
                                    imagePaths: allPaths,
                                    initialIndex: i,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(path),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, e, s) =>
                                    const Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Future<void> _showShareSheet({
    required String caption,
    required String? subject,
  }) async {
    final images = await ref.read(postImagesProvider(widget.item.post.id).future);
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
                  await Share.share(caption, subject: subject);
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
                      text: caption,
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
}
