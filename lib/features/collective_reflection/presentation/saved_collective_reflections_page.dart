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
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/app_bar_with_profile.dart';

class SavedCollectiveReflectionsPage extends ConsumerStatefulWidget {
  const SavedCollectiveReflectionsPage({super.key});

  @override
  ConsumerState<SavedCollectiveReflectionsPage> createState() => _SavedCollectiveReflectionsPageState();
}

class _SavedCollectiveReflectionsPageState extends ConsumerState<SavedCollectiveReflectionsPage> {
  List<CollectiveReflection> _collectiveReflections = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCollectiveReflections();
  }

  Future<void> _loadCollectiveReflections() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      final reflections = await repo.list();
      
      setState(() {
        _collectiveReflections = reflections;
        _isLoading = false;
      });
    } catch (e, stack) {
      Logger.error('Failed to load collective reflections', e, stack);
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCollectiveReflection(CollectiveReflection cr) async {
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
          'Are you sure you want to delete "${cr.title}"?',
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
      await repo.delete(cr.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Collective reflection deleted'),
            backgroundColor: Colors.green,
          ),
        );
        _loadCollectiveReflections();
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

  void _viewCollectiveReflection(CollectiveReflection cr) {
    context.go('/collective-reflection/${cr.id}');
  }

  Future<void> _exportCollectiveReflection(CollectiveReflection cr) async {
    try {
      // Build markdown content
      final buffer = StringBuffer();
      buffer.writeln('# ${cr.title}');
      buffer.writeln('');
      buffer.writeln('**Date Range:** ${cr.dateRange}');
      buffer.writeln('**Reflections:** ${cr.reflectionCount}');
      buffer.writeln('**Created:** ${DateFormat('MMM d, yyyy h:mm a').format(cr.createdAt)}');
      buffer.writeln('');
      buffer.writeln('---');
      buffer.writeln('');
      
      // Content
      buffer.writeln('## Content');
      buffer.writeln('');
      buffer.writeln(cr.content);
      buffer.writeln('');
      
      final content = buffer.toString();
      final bytes = Uint8List.fromList(content.codeUnits);
      
      // Create a markdown file
      final fileName = 'collective_reflection_${DateFormat('yyyy-MM-dd').format(cr.createdAt)}_${cr.id.substring(0, 8)}.md';
      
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
          subject: 'Collective Reflection: ${cr.title}',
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

  Future<void> _renameCollectiveReflection(CollectiveReflection cr) async {
    final titleController = TextEditingController(text: cr.title);
    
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
      await repo.updateTitle(cr.id, result);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Collective reflection renamed'),
            backgroundColor: Colors.green,
          ),
        );
        _loadCollectiveReflections();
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

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Saved Collective Reflections',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () => context.go('/collective-reflection'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              color: Colors.white,
            ),
            onPressed: () => context.go('/collective-reflection'),
            tooltip: 'Create New',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
              : _error != null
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
                        'Error loading collective reflections',
                        style: MetanoiaDesignSystem.titleMedium.copyWith(
                          color: MetanoiaDesignSystem.error,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingSM),
                      Text(
                        _error!,
                        style: MetanoiaDesignSystem.bodyMedium.copyWith(
                          color: MetanoiaDesignSystem.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingMD),
                      ElevatedButton(
                        onPressed: _loadCollectiveReflections,
                        style: MetanoiaDesignSystem.primaryButtonStyle,
                        child: Text(
                          'Retry',
                          style: MetanoiaDesignSystem.labelLarge.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : _collectiveReflections.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: MetanoiaDesignSystem.textTertiary,
                          ),
                          SizedBox(height: MetanoiaDesignSystem.spacingMD),
                          Text(
                            'No saved collective reflections',
                            style: MetanoiaDesignSystem.titleLarge.copyWith(
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                          ),
                          SizedBox(height: MetanoiaDesignSystem.spacingSM),
                          Text(
                            'Create your first collective reflection',
                            style: MetanoiaDesignSystem.bodyMedium.copyWith(
                              color: MetanoiaDesignSystem.textTertiary,
                            ),
                          ),
                          SizedBox(height: MetanoiaDesignSystem.spacingLG),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/collective-reflection'),
                            style: MetanoiaDesignSystem.primaryButtonStyle,
                            icon: Icon(
                              Icons.add,
                              color: MetanoiaDesignSystem.textPrimary,
                            ),
                            label: Text(
                              'Create Collective Reflection',
                              style: MetanoiaDesignSystem.labelLarge.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadCollectiveReflections,
                      child: ListView.builder(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                        itemCount: _collectiveReflections.length,
                        itemBuilder: (context, index) {
                          final cr = _collectiveReflections[index];
                          return Container(
                            margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingSM),
                            decoration: MetanoiaDesignSystem.translucentCardDecoration,
                            child: ListTile(
                              contentPadding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                              title: Text(
                                cr.title,
                                style: MetanoiaDesignSystem.titleMedium.copyWith(
                                  fontWeight: MetanoiaDesignSystem.semiBold,
                                  color: MetanoiaDesignSystem.textPrimary,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                  Text(
                                    cr.dateRange,
                                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                      color: MetanoiaDesignSystem.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: MetanoiaDesignSystem.spacingXS),
                                  Text(
                                    '${cr.reflectionCount} reflection${cr.reflectionCount == 1 ? '' : 's'} • ${DateFormat('MMM d, yyyy h:mm a').format(cr.createdAt)}',
                                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                                      color: MetanoiaDesignSystem.textTertiary,
                                    ),
                                  ),
                                  SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                  Text(
                                    cr.content.length > 150
                                        ? '${cr.content.substring(0, 150)}...'
                                        : cr.content,
                                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                      color: MetanoiaDesignSystem.textPrimary,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                icon: Icon(
                                  Icons.more_vert,
                                  color: MetanoiaDesignSystem.textPrimary,
                                ),
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'view',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.visibility,
                                          size: 20,
                                          color: MetanoiaDesignSystem.textOnLight,
                                        ),
                                        SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                        Text(
                                          'View',
                                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                            color: MetanoiaDesignSystem.textOnLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
                                  if (value == 'view') {
                                    _viewCollectiveReflection(cr);
                                  } else if (value == 'export') {
                                    _exportCollectiveReflection(cr);
                                  } else if (value == 'rename') {
                                    _renameCollectiveReflection(cr);
                                  } else if (value == 'delete') {
                                    _deleteCollectiveReflection(cr);
                                  }
                                },
                              ),
                              onTap: () => _viewCollectiveReflection(cr),
                            ),
                          );
                        },
                      ),
                    ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}



