enum MemoryCategory { note, important, project, idea }

class MemoryEntry {
  const MemoryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final MemoryCategory category;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category.name,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MemoryEntry.fromJson(Map<String, Object?> json) => MemoryEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        category: MemoryCategory.values.firstWhere(
          (value) => value.name == json['category'],
          orElse: () => MemoryCategory.note,
        ),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
