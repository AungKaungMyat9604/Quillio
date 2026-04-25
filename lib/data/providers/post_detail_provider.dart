import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/post.dart';
import 'repository_providers.dart';

final postDetailProvider =
    FutureProvider.autoDispose.family<PostListItem?, int>((ref, id) async {
  return ref.read(postRepositoryProvider).getPostWithDetails(id);
});

final postImagesProvider =
    FutureProvider.autoDispose.family<List<PostImage>, int>((ref, id) async {
  return ref.read(postRepositoryProvider).getImagesForPost(id);
});
