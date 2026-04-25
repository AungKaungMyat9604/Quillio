import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category.dart';
import '../models/tag.dart';
import 'repository_providers.dart';

final categoriesListProvider = FutureProvider<List<Category>>((ref) async {
  return ref.read(categoryRepositoryProvider).getAll();
});

final tagsListProvider = FutureProvider<List<Tag>>((ref) async {
  return ref.read(tagRepositoryProvider).getAll();
});
