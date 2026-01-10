class CollectiveReflection {
  final String id;
  final String title;
  final String content;
  final String dateRange;
  final int reflectionCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> reflectionIds; // IDs of reflections that were used

  CollectiveReflection({
    required this.id,
    required this.title,
    required this.content,
    required this.dateRange,
    required this.reflectionCount,
    required this.createdAt,
    required this.updatedAt,
    this.reflectionIds = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'dateRange': dateRange,
    'reflectionCount': reflectionCount,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'reflectionIds': reflectionIds,
  };

  static CollectiveReflection fromJson(Map<String, dynamic> j) => CollectiveReflection(
    id: j['id'] as String,
    title: j['title'] as String,
    content: j['content'] as String,
    dateRange: j['dateRange'] as String,
    reflectionCount: j['reflectionCount'] as int,
    createdAt: DateTime.parse(j['createdAt'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    reflectionIds: (j['reflectionIds'] as List?)?.cast<String>() ?? [],
  );
}






