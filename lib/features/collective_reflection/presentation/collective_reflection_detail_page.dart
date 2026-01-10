import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:file_saver/file_saver.dart';
import '../data/collective_reflection_repository.dart';
import '../data/collective_reflection.dart';
import '../../reflections/data/reflection_repository.dart';
import '../../reflections/data/reflection.dart';
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/app_bar_with_profile.dart';
import '../../../services/api_service.dart';

class CollectiveReflectionDetailPage extends ConsumerStatefulWidget {
  final String id;
  const CollectiveReflectionDetailPage({super.key, required this.id});

  @override
  ConsumerState<CollectiveReflectionDetailPage> createState() => _CollectiveReflectionDetailPageState();
}

class _CollectiveReflectionDetailPageState extends ConsumerState<CollectiveReflectionDetailPage> {
  CollectiveReflection? _collectiveReflection;
  bool _isLoading = true;
  String? _error;
  bool _isEnhancing = false;

  @override
  void initState() {
    super.initState();
    _loadCollectiveReflection();
  }

  Future<void> _loadCollectiveReflection() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      final reflection = await repo.get(widget.id);
      
      setState(() {
        _collectiveReflection = reflection;
        _isLoading = false;
        if (reflection == null) {
          _error = 'Collective reflection not found';
        }
      });
    } catch (e, stack) {
      Logger.error('Failed to load collective reflection', e, stack);
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _renameCollectiveReflection() async {
    if (_collectiveReflection == null) return;

    final titleController = TextEditingController(text: _collectiveReflection!.title);
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Text(
          'Rename Collective Reflection',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: TextField(
          controller: titleController,
          autofocus: true,
          style: MetanoiaDesignSystem.bodyMedium.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: 'Title',
            labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
              color: MetanoiaDesignSystem.textSecondary,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
              borderSide: BorderSide(
                color: MetanoiaDesignSystem.accentTeal,
                width: 2,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              final newTitle = titleController.text.trim();
              if (newTitle.isNotEmpty) {
                Navigator.of(context).pop(newTitle);
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: MetanoiaDesignSystem.accentTeal,
            ),
            child: Text(
              'Save',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.accentTeal,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return;

    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      await repo.updateTitle(_collectiveReflection!.id, result);
      
      // Reload the reflection to get updated data
      await _loadCollectiveReflection();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Collective reflection renamed'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stack) {
      Logger.error('Failed to rename collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to rename: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportCollectiveReflection() async {
    if (_collectiveReflection == null) return;

    try {
      // Build markdown content
      final buffer = StringBuffer();
      buffer.writeln('# ${_collectiveReflection!.title}');
      buffer.writeln('');
      buffer.writeln('**Date Range:** ${_collectiveReflection!.dateRange}');
      buffer.writeln('**Reflections:** ${_collectiveReflection!.reflectionCount}');
      buffer.writeln('**Created:** ${DateFormat('MMM d, yyyy h:mm a').format(_collectiveReflection!.createdAt)}');
      buffer.writeln('');
      buffer.writeln('---');
      buffer.writeln('');
      
      // Content
      buffer.writeln('## Content');
      buffer.writeln('');
      buffer.writeln(_collectiveReflection!.content);
      buffer.writeln('');
      
      final content = buffer.toString();
      final bytes = Uint8List.fromList(content.codeUnits);
      
      // Create a markdown file
      final fileName = 'collective_reflection_${DateFormat('yyyy-MM-dd').format(_collectiveReflection!.createdAt)}_${_collectiveReflection!.id.substring(0, 8)}.md';
      
      // Use FileSaver on web, Share on mobile
      if (kIsWeb) {
        await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          fileExtension: 'md',
          mimeType: MimeType.text,
        );
      } else {
        // Use share sheet on mobile
        await Share.shareXFiles(
          [XFile.fromData(
            bytes,
            name: fileName,
            mimeType: 'text/markdown',
          )],
          subject: 'Collective Reflection: ${_collectiveReflection!.title}',
          text: 'Collective Reflection Export',
        );
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(kIsWeb 
                ? '✅ Collective reflection exported successfully' 
                : '✅ Collective reflection shared successfully'),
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

  Future<void> _showEnhanceDialog() async {
    if (_collectiveReflection == null) return;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Text(
          'Enhance My Reflection',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose how you would like to enhance your collective reflection:',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            
            // Add Additional Details option
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop('add_details'),
              icon: Icon(
                Icons.edit_note,
                color: MetanoiaDesignSystem.accentTeal,
              ),
              label: Text(
                'Add Additional Details',
                style: MetanoiaDesignSystem.labelLarge.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: MetanoiaDesignSystem.spacingMD,
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
                side: BorderSide(
                  color: MetanoiaDesignSystem.accentTeal,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
              ),
            ),
            
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            
            // Add Another Reflection option
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop('add_reflection'),
              icon: Icon(
                Icons.add_circle_outline,
                color: MetanoiaDesignSystem.accentTeal,
              ),
              label: Text(
                'Add Another Reflection',
                style: MetanoiaDesignSystem.labelLarge.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: MetanoiaDesignSystem.spacingMD,
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
                side: BorderSide(
                  color: MetanoiaDesignSystem.accentTeal,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == 'add_details') {
      _showAddDetailsDialog();
    } else if (result == 'add_reflection') {
      _showAddReflectionDialog();
    }
  }

  Future<void> _showAddDetailsDialog() async {
    if (_collectiveReflection == null) return;

    final additionalDetailsController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Text(
          'Add Additional Details',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add more details to enhance your reflection:',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              TextField(
                controller: additionalDetailsController,
                autofocus: true,
                maxLines: 8,
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Additional Details',
                  hintText: 'Add any additional thoughts, insights, or context...',
                  labelStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textSecondary,
                  ),
                  hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                    color: MetanoiaDesignSystem.textTertiary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: MetanoiaDesignSystem.accentTeal,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final additionalDetails = additionalDetailsController.text.trim();
              Navigator.of(context).pop(additionalDetails);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MetanoiaDesignSystem.accentTeal,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Enhance Reflection',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ).then((additionalDetails) {
      if (additionalDetails != null && additionalDetails is String && additionalDetails.isNotEmpty) {
        _enhanceCollectiveReflection(additionalDetails);
      }
    });
  }

  Future<void> _showAddReflectionDialog() async {
    if (_collectiveReflection == null) return;

    // Show dialog to choose between existing reflection or create new
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Text(
          'Add Another Reflection',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose an existing reflection to merge or create a new one:',
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            
            // Select existing reflection option
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop('select_existing'),
              icon: Icon(
                Icons.check_circle_outline,
                color: MetanoiaDesignSystem.accentTeal,
              ),
              label: Text(
                'Select Existing Reflection',
                style: MetanoiaDesignSystem.labelLarge.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: MetanoiaDesignSystem.spacingMD,
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
                side: BorderSide(
                  color: MetanoiaDesignSystem.accentTeal,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
              ),
            ),
            
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            
            // Create new reflection option
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop('create_new'),
              icon: Icon(
                Icons.add_circle_outline,
                color: MetanoiaDesignSystem.accentTeal,
              ),
              label: Text(
                'Create New Reflection',
                style: MetanoiaDesignSystem.labelLarge.copyWith(
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: MetanoiaDesignSystem.spacingMD,
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
                side: BorderSide(
                  color: MetanoiaDesignSystem.accentTeal,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == 'select_existing') {
      _selectExistingReflection();
    } else if (result == 'create_new') {
      _createNewReflectionForMerge();
    }
  }

  Future<void> _selectExistingReflection() async {
    if (_collectiveReflection == null) return;

    try {
      final reflectionRepo = ref.read(reflectionRepositoryProvider);
      final reflections = await reflectionRepo.list();
      
      // Filter out reflections that are already in the collective reflection
      final existingReflectionIds = _collectiveReflection!.reflectionIds.toSet();
      final availableReflections = reflections.where(
        (r) => !existingReflectionIds.contains(r.id),
      ).toList();

      if (availableReflections.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No available reflections to add'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final selectedReflection = await showDialog<Reflection>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: MetanoiaDesignSystem.background,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 600),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                  child: Row(
                    children: [
                      Text(
                        'Select a Reflection',
                        style: MetanoiaDesignSystem.titleLarge.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: availableReflections.length,
                    itemBuilder: (context, index) {
                      final reflection = availableReflections[index];
                      return ListTile(
                        title: Text(
                          reflection.title,
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          DateFormat('MMM d, yyyy').format(reflection.createdAt),
                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                        onTap: () => Navigator.of(context).pop(reflection),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (selectedReflection != null) {
        _mergeReflectionIntoCollective(selectedReflection);
      }
    } catch (e, stack) {
      Logger.error('Failed to load reflections for selection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load reflections: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createNewReflectionForMerge() async {
    // Navigate to reflections list page where user can create new reflection
    // After creating, they can come back and select it
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('After creating your reflection, return here and select "Enhance My Reflection" → "Add Another Reflection" → "Select Existing Reflection"'),
          duration: Duration(seconds: 6),
          backgroundColor: Colors.blue,
        ),
      );
      context.go('/reflections');
    }
  }

  Future<void> _showReflectionsDialog() async {
    if (_collectiveReflection == null || _collectiveReflection!.reflectionIds.isEmpty) return;

    try {
      final reflectionRepo = ref.read(reflectionRepositoryProvider);
      final reflections = <Reflection>[];
      
      // Load all reflections
      for (final id in _collectiveReflection!.reflectionIds) {
        final reflection = await reflectionRepo.get(id);
        if (reflection != null) {
          reflections.add(reflection);
        }
      }
      
      // Sort by creation date (newest first)
      reflections.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: MetanoiaDesignSystem.background,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 600),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                  child: Row(
                    children: [
                      Text(
                        'Reflections Used',
                        style: MetanoiaDesignSystem.titleLarge.copyWith(
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: reflections.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                            child: Text(
                              'No reflections found',
                              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                          itemCount: reflections.length,
                          itemBuilder: (context, index) {
                            final reflection = reflections[index];
                            return ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: MetanoiaDesignSystem.spacingMD,
                                vertical: MetanoiaDesignSystem.spacingXS,
                              ),
                              title: Text(
                                reflection.title,
                                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                  fontWeight: MetanoiaDesignSystem.medium,
                                ),
                              ),
                              subtitle: Text(
                                DateFormat('MMM d, yyyy').format(reflection.createdAt),
                                style: MetanoiaDesignSystem.bodySmall.copyWith(
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                              ),
                              trailing: Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: MetanoiaDesignSystem.textSecondary,
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                context.go('/reflections/${reflection.id}');
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e, stack) {
      Logger.error('Failed to load reflections for dialog', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load reflections: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Get the base title without version suffix
  String _getBaseTitle(String title) {
    // Remove " (Enhanced X.X)" pattern from the end
    final enhancedPattern = RegExp(r'\s*\(Enhanced\s+\d+\.\d+\)\s*$');
    return title.replaceAll(enhancedPattern, '').trim();
  }

  /// Get the next version number for an enhanced reflection
  Future<double> _getNextVersionNumber(String baseTitle) async {
    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      final allReflections = await repo.list();
      
      // Find all reflections that match the base title
      final matchingReflections = allReflections.where((cr) {
        final crBaseTitle = _getBaseTitle(cr.title);
        return crBaseTitle == baseTitle;
      }).toList();
      
      if (matchingReflections.isEmpty) {
        return 1.0; // First enhanced version
      }
      
      // Extract version numbers from matching titles
      final versionPattern = RegExp(r'\(Enhanced\s+(\d+)\.(\d+)\)');
      final versions = <double>[];
      
      for (final cr in matchingReflections) {
        final match = versionPattern.firstMatch(cr.title);
        if (match != null) {
          final major = int.tryParse(match.group(1) ?? '0') ?? 0;
          final minor = int.tryParse(match.group(2) ?? '0') ?? 0;
          versions.add(major + (minor / 10));
        }
      }
      
      if (versions.isEmpty) {
        return 1.0; // No versions found, start at 1.0
      }
      
      // Find the highest version and increment
      final maxVersion = versions.reduce((a, b) => a > b ? a : b);
      return maxVersion + 1.0;
    } catch (e, stack) {
      Logger.error('Failed to get next version number', e, stack);
      return 1.0; // Default to 1.0 on error
    }
  }

  /// Format version number as "X.X"
  String _formatVersionNumber(double version) {
    final major = version.truncate();
    final minor = ((version - major) * 10).round();
    return '$major.$minor';
  }

  Future<void> _mergeReflectionIntoCollective(Reflection reflection) async {
    if (_collectiveReflection == null) return;

    setState(() {
      _isEnhancing = true;
    });

    try {
      // Format the reflection text to merge
      final reflectionParts = <String>[];
      if (reflection.title.isNotEmpty) reflectionParts.add('Title: ${reflection.title}');
      if (reflection.what.isNotEmpty) reflectionParts.add('What: ${reflection.what}');
      if (reflection.soWhat.isNotEmpty) reflectionParts.add('So What: ${reflection.soWhat}');
      if (reflection.nowWhat.isNotEmpty) reflectionParts.add('Now What: ${reflection.nowWhat}');
      final reflectionText = reflectionParts.join('\n\n');

      final apiService = ApiService();
      final enhancedContent = await apiService.enhanceCollectiveReflection(
        currentContent: _collectiveReflection!.content,
        additionalDetails: 'Merge the following reflection into the collective reflection:\n\n$reflectionText',
      );

      // Load all original reflections to calculate new date range
      final reflectionRepo = ref.read(reflectionRepositoryProvider);
      final allReflectionIds = [
        ..._collectiveReflection!.reflectionIds,
        reflection.id,
      ];
      
      // Load all reflections to calculate date range
      final allReflections = <Reflection>[];
      for (final id in allReflectionIds) {
        final r = await reflectionRepo.get(id);
        if (r != null) {
          allReflections.add(r);
        }
      }
      
      // Calculate new date range from all reflections
      String newDateRange;
      if (allReflections.isNotEmpty) {
        final dates = allReflections.map((r) => r.createdAt).toList()..sort();
        final format = DateFormat('MMM d, yyyy');
        newDateRange = '${format.format(dates.first)} - ${format.format(dates.last)}';
      } else {
        newDateRange = _collectiveReflection!.dateRange;
      }

      // Get base title and next version number
      final baseTitle = _getBaseTitle(_collectiveReflection!.title);
      final nextVersion = await _getNextVersionNumber(baseTitle);
      final versionStr = _formatVersionNumber(nextVersion);
      final newTitle = '$baseTitle (Enhanced $versionStr)';

      // Create a NEW collective reflection with enhanced content
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      
      final newCollectiveReflection = await repo.create(
        title: newTitle,
        content: enhancedContent,
        dateRange: newDateRange,
        reflectionCount: allReflectionIds.length,
        reflectionIds: allReflectionIds,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ New collective reflection created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to the new collective reflection
        context.go('/collective-reflection/${newCollectiveReflection.id}');
      }
    } catch (e, stack) {
      Logger.error('Failed to merge reflection into collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to merge reflection: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isEnhancing = false;
        });
      }
    }
  }

  Future<void> _enhanceCollectiveReflection(String additionalDetails) async {
    if (_collectiveReflection == null) return;

    setState(() {
      _isEnhancing = true;
    });

    try {
      final apiService = ApiService();
      final enhancedContent = await apiService.enhanceCollectiveReflection(
        currentContent: _collectiveReflection!.content,
        additionalDetails: additionalDetails,
      );

      // Get base title and next version number
      final baseTitle = _getBaseTitle(_collectiveReflection!.title);
      final nextVersion = await _getNextVersionNumber(baseTitle);
      final versionStr = _formatVersionNumber(nextVersion);
      final newTitle = '$baseTitle (Enhanced $versionStr)';

      // Create a NEW collective reflection with enhanced content
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      
      final newCollectiveReflection = await repo.create(
        title: newTitle,
        content: enhancedContent,
        dateRange: _collectiveReflection!.dateRange,
        reflectionCount: _collectiveReflection!.reflectionCount,
        reflectionIds: _collectiveReflection!.reflectionIds,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ New collective reflection created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to the new collective reflection
        context.go('/collective-reflection/${newCollectiveReflection.id}');
      }
    } catch (e, stack) {
      Logger.error('Failed to enhance collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to enhance: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isEnhancing = false;
        });
      }
    }
  }

  Future<void> _deleteCollectiveReflection() async {
    if (_collectiveReflection == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Text(
          'Delete Collective Reflection',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${_collectiveReflection!.title}"?',
          style: MetanoiaDesignSystem.bodyMedium.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: MetanoiaDesignSystem.error,
            ),
            child: Text(
              'Delete',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      await repo.delete(_collectiveReflection!.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Collective reflection deleted'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/collective-reflection/saved');
      }
    } catch (e, stack) {
      Logger.error('Failed to delete collective reflection', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Collective Reflection',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textPrimary,
          ),
          onPressed: () => context.go('/collective-reflection/saved'),
        ),
        actions: [
          if (_collectiveReflection != null)
            PopupMenuButton(
              icon: Icon(
                Icons.more_vert,
                color: MetanoiaDesignSystem.textPrimary,
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(
                        Icons.share,
                        size: 20,
                        color: MetanoiaDesignSystem.textOnLight,
                      ),
                      SizedBox(width: MetanoiaDesignSystem.spacingSM),
                      Text(
                        'Export',
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textOnLight,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit,
                        size: 20,
                        color: MetanoiaDesignSystem.textOnLight,
                      ),
                      SizedBox(width: MetanoiaDesignSystem.spacingSM),
                      Text(
                        'Rename',
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textOnLight,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete,
                        size: 20,
                        color: MetanoiaDesignSystem.error,
                      ),
                      SizedBox(width: MetanoiaDesignSystem.spacingSM),
                      Text(
                        'Delete',
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'export') {
                  _exportCollectiveReflection();
                } else if (value == 'rename') {
                  _renameCollectiveReflection();
                } else if (value == 'delete') {
                  _deleteCollectiveReflection();
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _collectiveReflection == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: MetanoiaDesignSystem.error,
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingMD),
                      Text(
                        _error ?? 'Collective reflection not found',
                        style: MetanoiaDesignSystem.titleMedium.copyWith(
                          color: MetanoiaDesignSystem.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingMD),
                      ElevatedButton(
                        onPressed: () => context.go('/collective-reflection/saved'),
                        style: MetanoiaDesignSystem.primaryButtonStyle,
                        child: Text(
                          'Go Back',
                          style: MetanoiaDesignSystem.labelLarge.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        _collectiveReflection!.title,
                        style: MetanoiaDesignSystem.headlineMedium.copyWith(
                          fontWeight: MetanoiaDesignSystem.bold,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingLG),
                      
                      // Metadata
                      Container(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                        decoration: MetanoiaDesignSystem.translucentCardDecoration,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                                SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                Text(
                                  'Date Range: ${_collectiveReflection!.dateRange}',
                                  style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                    color: MetanoiaDesignSystem.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingSM),
                            InkWell(
                              onTap: _collectiveReflection!.reflectionIds.isNotEmpty
                                  ? _showReflectionsDialog
                                  : null,
                              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: MetanoiaDesignSystem.spacingXS,
                                  vertical: MetanoiaDesignSystem.spacingXS,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.description,
                                      size: 18,
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      '${_collectiveReflection!.reflectionCount} reflection${_collectiveReflection!.reflectionCount == 1 ? '' : 's'}',
                                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                        color: _collectiveReflection!.reflectionIds.isNotEmpty
                                            ? MetanoiaDesignSystem.accentTeal
                                            : MetanoiaDesignSystem.textSecondary,
                                        decoration: _collectiveReflection!.reflectionIds.isNotEmpty
                                            ? TextDecoration.underline
                                            : TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingSM),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 18,
                                  color: MetanoiaDesignSystem.textSecondary,
                                ),
                                SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                Text(
                                  'Created: ${DateFormat('MMM d, yyyy h:mm a').format(_collectiveReflection!.createdAt)}',
                                  style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                    color: MetanoiaDesignSystem.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingLG),
                      
                      // Content
                      Text(
                        'Content',
                        style: MetanoiaDesignSystem.titleLarge.copyWith(
                          fontWeight: MetanoiaDesignSystem.semiBold,
                          color: MetanoiaDesignSystem.textPrimary,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingMD),
                      Container(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                        decoration: MetanoiaDesignSystem.translucentCardDecoration,
                        child: Text(
                          _collectiveReflection!.content,
                          style: MetanoiaDesignSystem.bodyLarge.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingLG),
                      
                      // Enhance my reflection button
                      if (!_isEnhancing)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showEnhanceDialog,
                            icon: Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                            ),
                            label: Text(
                              'Enhance My Reflection',
                              style: MetanoiaDesignSystem.labelLarge.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.purple.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                          decoration: BoxDecoration(
                            color: MetanoiaDesignSystem.accentTeal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: MetanoiaDesignSystem.accentTeal,
                              ),
                              SizedBox(width: MetanoiaDesignSystem.spacingMD),
                              Text(
                                'Enhancing reflection...',
                                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}
