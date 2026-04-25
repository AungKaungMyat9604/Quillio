class Tag {
  const Tag({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory Tag.fromMap(Map<String, Object?> m) {
    return Tag(
      id: m['id']! as int,
      name: m['name']! as String,
    );
  }
}
