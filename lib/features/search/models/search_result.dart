import '../../reflections/data/reflection.dart';

enum SearchResultType {
  reflection,
}

class SearchResult {
  final SearchResultType type;
  final String id;
  final String title;
  final String preview;
  final DateTime date;
  final Map<String, dynamic>? metadata;

  SearchResult({
    required this.type,
    required this.id,
    required this.title,
    required this.preview,
    required this.date,
    this.metadata,
  });

  factory SearchResult.fromReflection(Reflection reflection) {
    // Create preview from reflection content
    final previewParts = <String>[];
    if (reflection.what.isNotEmpty) {
      previewParts.add(reflection.what);
    }
    if (reflection.soWhat.isNotEmpty) {
      previewParts.add(reflection.soWhat);
    }
    if (reflection.nowWhat.isNotEmpty) {
      previewParts.add(reflection.nowWhat);
    }
    final preview = previewParts.join(' ').trim();
    
    return SearchResult(
      type: SearchResultType.reflection,
      id: reflection.id,
      title: reflection.title,
      preview: preview.length > 100 ? '${preview.substring(0, 100)}...' : preview,
      date: reflection.createdAt,
      metadata: {
        'tags': reflection.tags,
        'domains': reflection.domains,
        'hasAiImprovement': reflection.hasAiImprovement,
      },
    );
  }

}

class SearchResults {
  final List<SearchResult> reflections;
  final String query;

  SearchResults({
    required this.reflections,
    required this.query,
  });

  int get totalCount => reflections.length;
  
  bool get isEmpty => totalCount == 0;
  
  bool get hasResults => totalCount > 0;
}







