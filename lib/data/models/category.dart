class Category {
  const Category({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory Category.fromMap(Map<String, Object?> m) {
    return Category(
      id: m['id']! as int,
      name: m['name']! as String,
    );
  }
}
