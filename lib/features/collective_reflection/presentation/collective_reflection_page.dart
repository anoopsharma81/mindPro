import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../../reflections/data/reflection_repository.dart';
import '../../reflections/data/reflection.dart';
import '../data/collective_reflection_repository.dart';
import '../../../services/api_service.dart';
import '../../../core/logger.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/custom_date_range_picker.dart';
import '../../../core/design_system.dart';

enum TimeframePreset {
  thisMonth,
  lastMonth,
  yearToDate,
  last90Days,
  custom,
}

class CollectiveReflectionPage extends ConsumerStatefulWidget {
  const CollectiveReflectionPage({super.key});

  @override
  ConsumerState<CollectiveReflectionPage> createState() => _CollectiveReflectionPageState();
}

class _CollectiveReflectionPageState extends ConsumerState<CollectiveReflectionPage> {
  TimeframePreset _selectedPreset = TimeframePreset.custom;
  DateTime? _customStartDate;
  DateTime? _customEndDate;
  DateTimeRange? _customDateRange;
  
  List<Reflection> _reflections = [];
  String? _collectiveReflection;
  bool _isGenerating = false;
  bool _isLoading = false;
  bool _hasLoadedReflections = false; // Track if reflections have been loaded at least once
  String? _error;

  @override
  void initState() {
    super.initState();
    _updateDateRange();
    // Don't auto-load reflections - user will select timeframe and click Generate
  }

  void _updateDateRange() {
    final now = DateTime.now();
    switch (_selectedPreset) {
      case TimeframePreset.thisMonth:
        _customStartDate = DateTime(now.year, now.month, 1);
        _customEndDate = now;
        break;
      case TimeframePreset.lastMonth:
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        _customStartDate = lastMonth;
        _customEndDate = DateTime(now.year, now.month, 0);
        break;
      case TimeframePreset.yearToDate:
        _customStartDate = DateTime(now.year, 1, 1);
        _customEndDate = now;
        break;
      case TimeframePreset.last90Days:
        _customStartDate = now.subtract(const Duration(days: 90));
        _customEndDate = now;
        break;
      case TimeframePreset.custom:
        // Keep existing custom dates or set defaults
        _customStartDate ??= DateTime(now.year, now.month, 1);
        _customEndDate ??= now;
        break;
    }
    _customDateRange = DateTimeRange(start: _customStartDate!, end: _customEndDate!);
  }

  Future<void> _loadReflections() async {
    if (_customStartDate == null || _customEndDate == null) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      _collectiveReflection = null;
    });

    try {
      final repo = ref.read(reflectionRepositoryProvider);
      final reflections = await repo.listByDateRange(
        startDate: _customStartDate!,
        endDate: _customEndDate!,
      );
      
      setState(() {
        _reflections = reflections;
        _isLoading = false;
        _hasLoadedReflections = true; // Mark that we've attempted to load reflections
      });
      
      // Don't auto-generate - user must click Generate button
    } catch (e, stack) {
      Logger.error('Failed to load reflections', e, stack);
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _hasLoadedReflections = true; // Mark that we've attempted to load reflections
      });
    }
  }

  Future<void> _generateCollectiveReflection() async {
    if (_reflections.isEmpty) return;
    
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final apiService = ApiService();
      
      // Prepare reflection texts
      final reflectionTexts = _reflections.map((r) {
        final parts = <String>[];
        if (r.title.isNotEmpty) parts.add('Title: ${r.title}');
        if (r.what.isNotEmpty) parts.add('What: ${r.what}');
        if (r.soWhat.isNotEmpty) parts.add('So What: ${r.soWhat}');
        if (r.nowWhat.isNotEmpty) parts.add('Now What: ${r.nowWhat}');
        return parts.join('\n\n');
      }).toList();
      
      // Format date range string
      final dateRangeStr = _formatDateRange();
      
      // Generate collective reflection
      final collective = await apiService.generateCollectiveReflection(
        reflectionTexts: reflectionTexts,
        dateRange: dateRangeStr,
      );
      
      Logger.info('Received collective reflection, length: ${collective.length}');
      
      if (collective.isEmpty) {
        throw Exception('Collective reflection generation returned empty result. Please try again.');
      }
      
      setState(() {
        _collectiveReflection = collective;
        _isGenerating = false;
      });
    } catch (e, stack) {
      Logger.error('Failed to generate collective reflection', e, stack);
      setState(() {
        _error = 'Failed to generate collective reflection: ${e.toString()}';
        _isGenerating = false;
      });
    }
  }

  String _formatDateRange() {
    if (_customStartDate == null || _customEndDate == null) return '';
    final format = DateFormat('MMM d, yyyy');
    return '${format.format(_customStartDate!)} - ${format.format(_customEndDate!)}';
  }

  Future<void> _selectCustomDateRange() async {
    final now = DateTime.now();
    final initialRange = _customDateRange ?? DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
    
    final picked = await Navigator.push<DateTimeRange>(
      context,
      MaterialPageRoute(
        builder: (context) => CustomDateRangePicker(
          initialDateRange: initialRange,
          firstDate: DateTime(2020),
          lastDate: now,
        ),
      ),
    );
    
    if (picked != null) {
      setState(() {
        _selectedPreset = TimeframePreset.custom;
        _customStartDate = picked.start;
        _customEndDate = picked.end;
        _customDateRange = picked;
      });
      _loadReflections();
    }
  }

  Future<void> _saveCollectiveReflection() async {
    if (_collectiveReflection == null || _collectiveReflection!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No collective reflection to save'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      
      // Create a title from the date range
      final title = 'Collective Reflection - ${_formatDateRange()}';
      
      // Save to collective reflections repository
      await repo.create(
        title: title,
        content: _collectiveReflection!,
        dateRange: _formatDateRange(),
        reflectionCount: _reflections.length,
        reflectionIds: _reflections.map((r) => r.id).toList(),
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Collective reflection saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to saved collective reflections list
        context.go('/collective-reflection/saved');
      }
    } catch (e, stack) {
      Logger.error('Failed to save collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportToPDF() async {
    if (_collectiveReflection == null || _reflections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No collective reflection to export'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // Build markdown content
      final buffer = StringBuffer();
      buffer.writeln('# Collective Reflection');
      buffer.writeln('');
      buffer.writeln('**Date Range:** ${_formatDateRange()}');
      buffer.writeln('**Number of Reflections:** ${_reflections.length}');
      buffer.writeln('');
      buffer.writeln('---');
      buffer.writeln('');
      buffer.writeln('## Collective Reflection');
      buffer.writeln('');
      buffer.writeln(_collectiveReflection!);
      buffer.writeln('');
      buffer.writeln('---');
      buffer.writeln('');
      buffer.writeln('## Reflections Included');
      buffer.writeln('');
      
      for (var i = 0; i < _reflections.length; i++) {
        final r = _reflections[i];
        buffer.writeln('### ${i + 1}. ${r.title}');
        buffer.writeln('');
        buffer.writeln('**Date:** ${DateFormat('MMM d, yyyy').format(r.createdAt)}');
        buffer.writeln('');
        if (r.what.isNotEmpty) {
          buffer.writeln('**What:** ${r.what}');
          buffer.writeln('');
        }
        if (r.soWhat.isNotEmpty) {
          buffer.writeln('**So What:** ${r.soWhat}');
          buffer.writeln('');
        }
        if (r.nowWhat.isNotEmpty) {
          buffer.writeln('**Now What:** ${r.nowWhat}');
          buffer.writeln('');
        }
        buffer.writeln('');
      }
      
      final content = buffer.toString();
      final bytes = content.codeUnits.map((c) => c).toList();
      
      // Create a text file (can be converted to PDF by user or system)
      final fileName = 'collective_reflection_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.md';
      
      // Use share sheet
      await Share.shareXFiles(
        [XFile.fromData(
          Uint8List.fromList(bytes),
          name: fileName,
          mimeType: 'text/markdown',
        )],
        subject: 'Collective Reflection - ${_formatDateRange()}',
        text: 'Collective Reflection Export',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Collective reflection exported successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stack) {
      Logger.error('Failed to export collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Collective Reflection',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.folder),
            onPressed: () => context.go('/collective-reflection/saved'),
            tooltip: 'View Saved',
          ),
          if (_collectiveReflection != null && _reflections.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveCollectiveReflection,
              tooltip: 'Save Collective Reflection',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _exportToPDF,
              tooltip: 'Export',
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeframe selector
            Container(
              decoration: MetanoiaDesignSystem.translucentCardDecoration,
              padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Timeframe',
                    style: MetanoiaDesignSystem.headlineSmall.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                      fontWeight: MetanoiaDesignSystem.bold,
                    ),
                  ),
                  SizedBox(height: MetanoiaDesignSystem.spacingMD),
                  
                  // Preset buttons
                  Wrap(
                    spacing: MetanoiaDesignSystem.spacingSM,
                    runSpacing: MetanoiaDesignSystem.spacingSM,
                    children: [
                      _buildPresetButton('Custom Range', TimeframePreset.custom),
                      _buildPresetButton('This Month', TimeframePreset.thisMonth),
                      _buildPresetButton('Last Month', TimeframePreset.lastMonth),
                      _buildPresetButton('Year to Date', TimeframePreset.yearToDate),
                      _buildPresetButton('Last 90 Days', TimeframePreset.last90Days),
                    ],
                  ),
                  
                  SizedBox(height: MetanoiaDesignSystem.spacingMD),
                  
                  // Date range display
                  if (_customStartDate != null && _customEndDate != null) ...[
                    Container(
                      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                      decoration: BoxDecoration(
                        color: MetanoiaDesignSystem.accentTeal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: MetanoiaDesignSystem.accentTeal,
                            size: 20,
                          ),
                          SizedBox(width: MetanoiaDesignSystem.spacingSM),
                          Expanded(
                            child: Text(
                              _formatDateRange(),
                              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                fontWeight: MetanoiaDesignSystem.medium,
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                          ),
                          if (_selectedPreset == TimeframePreset.custom)
                            TextButton(
                              onPressed: _selectCustomDateRange,
                              style: TextButton.styleFrom(
                                foregroundColor: MetanoiaDesignSystem.accentTeal,
                              ),
                              child: Text(
                                'Change',
                                style: MetanoiaDesignSystem.labelMedium.copyWith(
                                  color: MetanoiaDesignSystem.accentTeal,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            
            // Reflections count and Generate button
            if (!_isLoading && _reflections.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                decoration: BoxDecoration(
                  color: MetanoiaDesignSystem.semanticSuccess.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.description,
                      color: MetanoiaDesignSystem.semanticSuccess,
                      size: 20,
                    ),
                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                    Expanded(
                      child: Text(
                        '${_reflections.length} reflection${_reflections.length == 1 ? '' : 's'} found',
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          fontWeight: MetanoiaDesignSystem.medium,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              if (_collectiveReflection == null && !_isGenerating)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _generateCollectiveReflection,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate Collective Reflection'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.purple.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
            ],
            
            // Loading state
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            
            // Error state
            if (_error != null) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                decoration: BoxDecoration(
                  color: MetanoiaDesignSystem.semanticError.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  border: Border.all(color: MetanoiaDesignSystem.semanticError.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: MetanoiaDesignSystem.semanticError,
                    ),
                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                    Expanded(
                      child: Text(
                        _error!,
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.semanticError,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Empty state - only show if reflections have been loaded at least once
            if (!_isLoading && _error == null && _reflections.isEmpty && _hasLoadedReflections) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingXXL),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: MetanoiaDesignSystem.textSecondary,
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    Text(
                      'No reflections found',
                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    Text(
                      'Try selecting a different date range',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Initial state - show when no date range has been selected yet
            if (!_isLoading && _error == null && !_hasLoadedReflections) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingXXL),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 64,
                      color: MetanoiaDesignSystem.accentTeal.withOpacity(0.5),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    Text(
                      'Select a date range',
                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    Text(
                      'Choose a timeframe above to find reflections',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            
            // Generating state
            if (_isGenerating) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      color: MetanoiaDesignSystem.accentTeal,
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    Text(
                      'Generating collective reflection...',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Collective reflection display
            if (_collectiveReflection != null && !_isGenerating) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              Container(
                decoration: MetanoiaDesignSystem.translucentCardDecoration,
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: Colors.purple.shade400,
                        ),
                        SizedBox(width: MetanoiaDesignSystem.spacingSM),
                        Text(
                          'Collective Reflection',
                          style: MetanoiaDesignSystem.headlineSmall.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            fontWeight: MetanoiaDesignSystem.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    Text(
                      _collectiveReflection!,
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        height: 1.6,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildPresetButton(String label, TimeframePreset preset) {
    final isSelected = _selectedPreset == preset;
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _selectedPreset = preset;
          _collectiveReflection = null; // Clear existing reflection when changing timeframe
        });
        _updateDateRange();
        _loadReflections(); // This will set _hasLoadedReflections = true
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? MetanoiaDesignSystem.accentTeal.withOpacity(0.2)
            : Colors.transparent,
        side: BorderSide(
          color: isSelected
              ? MetanoiaDesignSystem.accentTeal
              : MetanoiaDesignSystem.borderLight,
          width: isSelected ? 2 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: MetanoiaDesignSystem.spacingMD,
          vertical: MetanoiaDesignSystem.spacingSM,
        ),
      ),
      child: Text(
        label,
        style: MetanoiaDesignSystem.labelMedium.copyWith(
          color: isSelected
              ? MetanoiaDesignSystem.accentTeal
              : MetanoiaDesignSystem.textSecondary,
          fontWeight: isSelected
              ? MetanoiaDesignSystem.semiBold
              : MetanoiaDesignSystem.regular,
        ),
      ),
    );
  }
}

