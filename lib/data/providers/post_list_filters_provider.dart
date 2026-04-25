import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/post.dart';
import 'repository_providers.dart';

class PostListFilters {
  const PostListFilters({
    this.search = '',
    this.categoryId,
    this.tagId,
  });

  final String search;
  final int? categoryId;
  final int? tagId;
}

final postListFiltersProvider =
    NotifierProvider<PostListFiltersNotifier, PostListFilters>(
  PostListFiltersNotifier.new,
);

class PostListFiltersNotifier extends Notifier<PostListFilters> {
  @override
  PostListFilters build() => const PostListFilters();

  void setSearch(String v) {
    state = PostListFilters(
      search: v,
      categoryId: state.categoryId,
      tagId: state.tagId,
    );
  }

  void setCategoryId(int? id) {
    state = PostListFilters(
      search: state.search,
      categoryId: id,
      tagId: state.tagId,
    );
  }

  void setTagId(int? id) {
    state = PostListFilters(
      search: state.search,
      categoryId: state.categoryId,
      tagId: id,
    );
  }
}

final postsListProvider = FutureProvider<List<PostListItem>>((ref) async {
  final f = ref.watch(postListFiltersProvider);
  return ref.read(postRepositoryProvider).listPosts(
        searchQuery: f.search.trim().isEmpty ? null : f.search.trim(),
        categoryId: f.categoryId,
        tagId: f.tagId,
      );
});
