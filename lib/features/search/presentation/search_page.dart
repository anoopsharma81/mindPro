import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/search_service.dart';
import '../models/search_result.dart';
import '../../reflections/data/reflection.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../core/design_system.dart';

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
    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Search',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textOnLight,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textOnLight,
          ),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
            child: Container(
              decoration: MetanoiaDesignSystem.translucentCardDecoration,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Search reflections, CPD entries...',
                  hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: MetanoiaDesignSystem.spacingMD,
                    vertical: MetanoiaDesignSystem.spacingMD,
                  ),
                ),
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (query) => _performSearch(query),
              ),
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
              color: MetanoiaDesignSystem.textSecondary.withOpacity(0.5),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            Text(
              'Start typing to search...',
              style: MetanoiaDesignSystem.titleMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingSM),
            Text(
              'Search across your reflections',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    // Searching
    if (_isSearching) {
      return Center(
        child: CircularProgressIndicator(
          color: MetanoiaDesignSystem.accentTeal,
        ),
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
      padding: EdgeInsets.symmetric(horizontal: MetanoiaDesignSystem.spacingMD),
      children: [
        // Reflections section
        if (results.reflections.isNotEmpty) ...[
          _buildSectionHeader(
            icon: Icons.psychology,
            title: 'Reflections',
            count: results.reflections.length,
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingSM),
          ...results.reflections.map((result) => _buildResultCard(result)),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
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
        Icon(
          icon,
          color: MetanoiaDesignSystem.accentTeal,
          size: 20,
        ),
        SizedBox(width: MetanoiaDesignSystem.spacingSM),
        Text(
          title,
          style: MetanoiaDesignSystem.titleMedium.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
        SizedBox(width: MetanoiaDesignSystem.spacingSM),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: MetanoiaDesignSystem.spacingSM,
            vertical: MetanoiaDesignSystem.spacingXS,
          ),
          decoration: BoxDecoration(
            color: MetanoiaDesignSystem.accentTeal.withOpacity(0.2),
            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
          ),
          child: Text(
            '$count',
            style: MetanoiaDesignSystem.labelSmall.copyWith(
              color: MetanoiaDesignSystem.accentTeal,
              fontWeight: MetanoiaDesignSystem.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(SearchResult result) {
    final isReflection = result.type == SearchResultType.reflection;
    final icon = isReflection ? Icons.psychology : Icons.school;
    final iconColor = isReflection 
        ? MetanoiaDesignSystem.accentTeal
        : Colors.green.shade400;

    return Container(
      margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingSM),
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      child: InkWell(
        onTap: () => _navigateToResult(result),
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
        child: Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingMD),
                  Expanded(
                    child: Text(
                      result.title,
                      style: MetanoiaDesignSystem.titleSmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: MetanoiaDesignSystem.textSecondary,
                    size: 20,
                  ),
                ],
              ),
              if (result.preview.isNotEmpty) ...[
                SizedBox(height: MetanoiaDesignSystem.spacingSM),
                Text(
                  result.preview,
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              SizedBox(height: MetanoiaDesignSystem.spacingSM),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingXS),
                  Text(
                    _formatDate(result.date),
                    style: MetanoiaDesignSystem.labelSmall.copyWith(
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                  ),
                  if (result.metadata != null && result.metadata!['tags'] != null) ...[
                    SizedBox(width: MetanoiaDesignSystem.spacingMD),
                    Icon(
                      Icons.tag,
                      size: 14,
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    SizedBox(width: MetanoiaDesignSystem.spacingXS),
                    Text(
                      '${(result.metadata!['tags'] as List).length} tags',
                      style: MetanoiaDesignSystem.labelSmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                  ],
                  if (result.metadata != null && result.metadata!['hours'] != null) ...[
                    SizedBox(width: MetanoiaDesignSystem.spacingMD),
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    SizedBox(width: MetanoiaDesignSystem.spacingXS),
                    Text(
                      '${result.metadata!['hours']} hours',
                      style: MetanoiaDesignSystem.labelSmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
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







