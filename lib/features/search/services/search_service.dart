import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../reflections/data/reflection_repository.dart';
import '../../reflections/data/reflection.dart';
import '../models/search_result.dart';

class SearchService {
  final ReflectionRepository reflectionRepo;

  SearchService({
    required this.reflectionRepo,
  });

  /// Search across all content types
  Future<SearchResults> search(String query) async {
    if (query.trim().isEmpty) {
      return SearchResults(
        reflections: [],
        query: query,
      );
    }

    // Search reflections
    final reflections = await reflectionRepo.search(query);

    // Convert to SearchResult objects
    final reflectionResults = reflections
        .map((r) => SearchResult.fromReflection(r))
        .toList();

    return SearchResults(
      reflections: reflectionResults,
      query: query,
    );
  }
}

/// Riverpod provider for search service
final searchServiceProvider = Provider<SearchService>((ref) {
  return SearchService(
    reflectionRepo: ref.read(reflectionRepositoryProvider),
  );
});

