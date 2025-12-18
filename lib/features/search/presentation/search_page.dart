import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/search_service.dart';
import '../models/search_result.dart';
import '../../reflections/data/reflection.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  
  SearchResults? _results;
  bool _isSearching = false;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    
    // Auto-focus search field when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _results = null;
        _currentQuery = '';
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Debounce search by 300ms
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = null;
        _currentQuery = '';
        _isSearching = false;
      });
      return;
    }

    try {
      final searchService = ref.read(searchServiceProvider);
      final results = await searchService.search(query);
      
      if (mounted) {
        setState(() {
          _results = results;
          _currentQuery = query;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.requestFocus();
  }

  void _navigateToResult(SearchResult result) {
    switch (result.type) {
      case SearchResultType.reflection:
        context.go('/reflections/${result.id}');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C2F37),
      appBar: AppBar(
        title: const Text('Search'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search reflections, CPD entries...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF5F3F0).withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: const Color(0xFFF5F3F0).withOpacity(0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: const Color(0xFFF5F3F0).withOpacity(0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFF5F3F0),
                    width: 2,
                  ),
                ),
              ),
              style: const TextStyle(color: Color(0xFFF5F3F0)),
              textInputAction: TextInputAction.search,
              onSubmitted: (query) => _performSearch(query),
            ),
          ),

          // Results
          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildResults() {
    // No search yet
    if (_results == null && !_isSearching && _currentQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: const Color(0xFFF5F3F0).withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Start typing to search...',
              style: TextStyle(
                color: const Color(0xFFF5F3F0).withOpacity(0.6),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Search across your reflections',
              style: TextStyle(
                color: const Color(0xFFF5F3F0).withOpacity(0.4),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    // Searching
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // No results
    if (_results != null && _results!.isEmpty) {
      return EmptySearchState(searchQuery: _currentQuery);
    }

    // Has results
    if (_results != null && _results!.hasResults) {
      return _buildResultsList();
    }

    return const SizedBox.shrink();
  }

  Widget _buildResultsList() {
    final results = _results!;
    
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // Reflections section
        if (results.reflections.isNotEmpty) ...[
          _buildSectionHeader(
            icon: Icons.psychology,
            title: 'Reflections',
            count: results.reflections.length,
          ),
          const SizedBox(height: 8),
          ...results.reflections.map((result) => _buildResultCard(result)),
          const SizedBox(height: 24),
        ],

      ],
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required int count,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF5F3F0), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFF5F3F0),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F0).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: Color(0xFFF5F3F0),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(SearchResult result) {
    final isReflection = result.type == SearchResultType.reflection;
    final icon = isReflection ? Icons.psychology : Icons.school;
    final color = isReflection 
        ? Colors.blue.withOpacity(0.2)
        : Colors.green.withOpacity(0.2);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1A3A42),
      child: InkWell(
        onTap: () => _navigateToResult(result),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: const Color(0xFFF5F3F0), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      result.title,
                      style: const TextStyle(
                        color: Color(0xFFF5F3F0),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0xFFF5F3F0),
                    size: 20,
                  ),
                ],
              ),
              if (result.preview.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  result.preview,
                  style: TextStyle(
                    color: const Color(0xFFF5F3F0).withOpacity(0.7),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: const Color(0xFFF5F3F0).withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(result.date),
                    style: TextStyle(
                      color: const Color(0xFFF5F3F0).withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                  if (result.metadata != null && result.metadata!['tags'] != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.tag,
                      size: 14,
                      color: const Color(0xFFF5F3F0).withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${(result.metadata!['tags'] as List).length} tags',
                      style: TextStyle(
                        color: const Color(0xFFF5F3F0).withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (result.metadata != null && result.metadata!['hours'] != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: const Color(0xFFF5F3F0).withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${result.metadata!['hours']} hours',
                      style: TextStyle(
                        color: const Color(0xFFF5F3F0).withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      return '${date.year}/${date.month}/${date.day}';
    }
  }
}







