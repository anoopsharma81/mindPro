import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:file_saver/file_saver.dart';
import '../data/reflection_repository.dart';
import '../data/reflection.dart';
import '../../../common/widgets/gmc_domain_selector.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/app_bar_with_profile.dart';
import '../../../features/auth/auth_provider.dart';
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
import '../../../common/models/gmc_domain.dart';
import 'voice_note_flow_page.dart';
import 'widgets/document_source_selector.dart';
import 'reflection_from_document_page.dart';

class ReflectionsListPage extends ConsumerStatefulWidget {
  const ReflectionsListPage({super.key});
  @override ConsumerState<ReflectionsListPage> createState() => _ReflectionsListPageState();
}

class _ReflectionsListPageState extends ConsumerState<ReflectionsListPage> {
  List<Reflection> _items = [];
  String _q = '';

  Future<void> _load() async {
    setState(()=>_items=[]);
    final repo = ref.read(reflectionRepositoryProvider);
    final selectedYear = ref.read(selectedYearProvider);
    Logger.info('Loading reflections for year: $selectedYear');
    try {
      final list = _q.isEmpty ? await repo.list() : await repo.search(_q);
      Logger.info('Loaded ${list.length} reflections for year $selectedYear');
      setState(()=>_items=list);
    } catch (e, stack) {
      Logger.error('Failed to load reflections', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading reflections: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override 
  void initState() { 
    super.initState(); 
    _load();
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload when coming back from another page (e.g., after saving a voice reflection)
    // This ensures we get fresh data from Firestore
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _load();
      }
    });
  }

  void _viewReflection(Reflection r) {
    context.go('/reflections/${r.id}');
  }

  void _editReflection(Reflection r) {
    context.go('/reflections/${r.id}');
  }

  Future<void> _deleteReflection(Reflection r) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MetanoiaDesignSystem.background,
        title: Row(
          children: [
            Icon(Icons.warning, color: MetanoiaDesignSystem.error),
            SizedBox(width: MetanoiaDesignSystem.spacingSM),
            Text(
              'Delete Reflection?',
              style: MetanoiaDesignSystem.titleLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${r.title}"?\n\nThis action cannot be undone.',
          style: MetanoiaDesignSystem.bodyMedium.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: MetanoiaDesignSystem.error,
            ),
            child: Text(
              'Delete',
              style: MetanoiaDesignSystem.labelLarge.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repo = ref.read(reflectionRepositoryProvider);
      await repo.remove(r.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Reflection deleted'),
            backgroundColor: Colors.green,
          ),
        );
        _load();
      }
    } catch (e, stack) {
      Logger.error('Failed to delete reflection', e, stack);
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

  Future<void> _exportReflection(Reflection r) async {
    try {
      // Build markdown content
      final buffer = StringBuffer();
      buffer.writeln('# ${r.title}');
      buffer.writeln('');
      buffer.writeln('**Date:** ${DateFormat('MMM d, yyyy h:mm a').format(r.createdAt)}');
      buffer.writeln('');
      
      // GMC Domains
      if (r.domains != null && r.domains!.isNotEmpty) {
        final domainNames = r.domains!.map((d) => GmcDomain.fromNumber(d).name).join(', ');
        buffer.writeln('**GMC Domains:** $domainNames');
        buffer.writeln('');
      }
      
      // Tags
      if (r.tags.isNotEmpty) {
        buffer.writeln('**Tags:** ${r.tags.join(', ')}');
        buffer.writeln('');
      }
      
      buffer.writeln('---');
      buffer.writeln('');
      
      // Reflection content
      if (r.what.isNotEmpty) {
        buffer.writeln('## What');
        buffer.writeln('');
        buffer.writeln(r.what);
        buffer.writeln('');
      }
      
      if (r.soWhat.isNotEmpty) {
        buffer.writeln('## So What');
        buffer.writeln('');
        buffer.writeln(r.soWhat);
        buffer.writeln('');
      }
      
      if (r.nowWhat.isNotEmpty) {
        buffer.writeln('## Now What');
        buffer.writeln('');
        buffer.writeln(r.nowWhat);
        buffer.writeln('');
      }
      
      // Score and rating
      if (r.score != null) {
        buffer.writeln('**Quality Score:** ${(r.score! * 100).toStringAsFixed(0)}%');
        buffer.writeln('');
      }
      
      if (r.rating != null) {
        buffer.writeln('**Rating:** ${r.ratingDisplay}');
        buffer.writeln('');
      }
      
      final content = buffer.toString();
      final bytes = Uint8List.fromList(content.codeUnits);
      
      // Create a markdown file
      final fileName = 'reflection_${DateFormat('yyyy-MM-dd').format(r.createdAt)}_${r.id.substring(0, 8)}.md';
      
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
          subject: 'Reflection: ${r.title}',
          text: 'Reflection Export',
        );
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(kIsWeb 
                ? '✅ Reflection exported successfully' 
                : '✅ Reflection shared successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stack) {
      Logger.error('Failed to export reflection', e, stack);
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

  void _showCreateOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
        decoration: BoxDecoration(
          color: MetanoiaDesignSystem.surfaceDark,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(MetanoiaDesignSystem.radiusXL),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: MetanoiaDesignSystem.spacingMD),
                decoration: BoxDecoration(
                  color: MetanoiaDesignSystem.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            Text(
              'Create Reflection',
              style: MetanoiaDesignSystem.headlineMedium.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
                fontWeight: MetanoiaDesignSystem.bold,
              ),
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            
            // Manual option
            _buildOptionCard(
              context: sheetContext,
              icon: Icons.edit,
              iconColor: MetanoiaDesignSystem.accentBlue,
              iconBgColor: MetanoiaDesignSystem.accentBlue.withOpacity(0.1),
              title: 'Write Manually',
              subtitle: 'Type your reflection',
              onTap: () {
                Navigator.pop(sheetContext);
                context.go('/reflections/new');
              },
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingSM),
            
            // Voice note option
            _buildOptionCard(
              context: sheetContext,
              icon: Icons.mic,
              iconColor: Colors.red.shade600,
              iconBgColor: Colors.red.shade600.withOpacity(0.1),
              title: 'Record Voice Note',
              subtitle: 'Speak and transcribe',
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VoiceNoteFlowPage(),
                  ),
                );
              },
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingSM),
            
            // AI Document extraction option
            _buildOptionCard(
              context: sheetContext,
              icon: Icons.auto_awesome,
              iconColor: Colors.white,
              iconBgColor: Colors.purple.shade400,
              isGradient: true,
              title: 'Extract from Document',
              subtitle: 'Metanoia extracts from any file type',
              onTap: () {
                Navigator.pop(sheetContext);
                DocumentSourceSelector.show(
                  context,
                  onTakePhoto: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReflectionFromDocumentPage(
                          sourceType: 'camera',
                        ),
                      ),
                    );
                  },
                  onChooseGallery: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReflectionFromDocumentPage(
                          sourceType: 'gallery',
                        ),
                      ),
                    );
                  },
                  onUploadDocument: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReflectionFromDocumentPage(
                          sourceType: 'document',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingSM),
            
            // Metanoia reflection option
            _buildOptionCard(
              context: sheetContext,
              icon: Icons.psychology,
              iconColor: MetanoiaDesignSystem.accentTeal,
              iconBgColor: MetanoiaDesignSystem.accentTeal.withOpacity(0.1),
              title: 'Metanoia Reflection',
              subtitle: 'Structured clinical reflection framework',
              onTap: () {
                Navigator.pop(sheetContext);
                context.go('/metanoia/new');
              },
            ),
            SizedBox(height: MetanoiaDesignSystem.spacingMD),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to year changes and reload when year changes
    ref.listen(selectedYearProvider, (previous, next) {
      if (previous != next && mounted) {
        Logger.info('Year changed from $previous to $next, reloading reflections');
        _load();
      }
    });
    
    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Reflections',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              color: Colors.white,
            ),
            onPressed: _showCreateOptions,
            tooltip: 'Create Reflection',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red.shade600,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const VoiceNoteFlowPage(),
            ),
          );
        },
        child: Icon(
          Icons.mic,
          color: MetanoiaDesignSystem.textPrimary,
        ),
      ),
      body: Column(children: [
        // Search bar
        Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
          child: Container(
            decoration: MetanoiaDesignSystem.translucentCardDecoration,
            child: TextField(
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.search,
                  color: MetanoiaDesignSystem.textSecondary,
                ),
                hintText: 'Search',
                hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                  color: MetanoiaDesignSystem.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: MetanoiaDesignSystem.spacingMD,
                  vertical: MetanoiaDesignSystem.spacingMD,
                ),
              ),
              onChanged: (v){ _q=v; _load(); },
            ),
          ),
        ),
        Expanded(
          child: _items.isEmpty
            ? (_q.isNotEmpty 
                ? EmptySearchState(searchQuery: _q)
                : EmptyReflectionsState(
                    onCreateFirst: () => context.go('/reflections/new'),
                  ))
            : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (c,i){
                  final r=_items[i];
                  // Format date and time
                  final dateFormat = DateFormat('MMM d, yyyy');
                  final timeFormat = DateFormat('h:mm a');
                  final createdDate = dateFormat.format(r.createdAt);
                  final createdTime = timeFormat.format(r.createdAt);
                  final isToday = r.createdAt.day == DateTime.now().day &&
                                  r.createdAt.month == DateTime.now().month &&
                                  r.createdAt.year == DateTime.now().year;
                  
                  return Dismissible(
                    key: Key(r.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    confirmDismiss: (direction) async {
                      // Show confirmation dialog
                      return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF0C2F37),
                          title: const Row(
                            children: [
                              Icon(Icons.warning, color: Colors.red),
                              SizedBox(width: 12),
                              Text(
                                'Delete Reflection?',
                                style: TextStyle(color: Color(0xFFF5F3F0)),
                              ),
                            ],
                          ),
                          content: Text(
                            'Are you sure you want to delete "${r.title}"?\n\nThis action cannot be undone.',
                            style: const TextStyle(color: Color(0xFFF5F3F0)),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(color: Color(0xFFF5F3F0)),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      ) ?? false;
                    },
                    onDismissed: (direction) async {
                      try {
                        final repo = ref.read(reflectionRepositoryProvider);
                        await repo.remove(r.id);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Reflection deleted'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _load(); // Reload the list
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to delete reflection: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          _load(); // Reload to restore the item
                        }
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: MetanoiaDesignSystem.spacingMD,
                        vertical: MetanoiaDesignSystem.spacingSM,
                      ),
                      decoration: MetanoiaDesignSystem.translucentCardDecoration,
                      child: InkWell(
                        onTap: () => context.go('/reflections/${r.id}'),
                        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
                        child: Padding(
                          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title
                                    Text(
                                      r.title,
                                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                                        color: MetanoiaDesignSystem.textPrimary,
                                        fontWeight: MetanoiaDesignSystem.semiBold,
                                      ),
                                    ),
                                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                    
                                    // Date and time
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 14,
                                          color: MetanoiaDesignSystem.textSecondary,
                                        ),
                                        SizedBox(width: MetanoiaDesignSystem.spacingXS),
                                        Text(
                                          isToday ? 'Today at $createdTime' : '$createdDate at $createdTime',
                                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                                            color: MetanoiaDesignSystem.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    // Tags
                                    if (r.tags.isNotEmpty) ...[
                                      SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                      Text(
                                        r.tags.join(', '),
                                        style: MetanoiaDesignSystem.bodySmall.copyWith(
                                          color: MetanoiaDesignSystem.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    
                                    // GMC Domain chips
                                    if (r.domains != null && r.domains!.isNotEmpty) ...[
                                      SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                      GmcDomainChips(domains: r.domains!, compact: true),
                                    ],
                                    
                                    // Score
                                    if (r.score != null) ...[
                                      SizedBox(height: MetanoiaDesignSystem.spacingSM),
                                      Text(
                                        'Score: ${(r.score! * 100).toStringAsFixed(0)}%',
                                        style: MetanoiaDesignSystem.bodySmall.copyWith(
                                          color: MetanoiaDesignSystem.accentTeal,
                                          fontWeight: MetanoiaDesignSystem.medium,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              
                              // Rating trailing
                              if (r.hasRating) ...[
                                SizedBox(width: MetanoiaDesignSystem.spacingMD),
                                Text(
                                  r.ratingDisplay,
                                  style: MetanoiaDesignSystem.titleMedium.copyWith(
                                    color: MetanoiaDesignSystem.textPrimary,
                                  ),
                                ),
                              ],
                              
                              // Three-dot menu
                              SizedBox(width: MetanoiaDesignSystem.spacingSM),
                              PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert,
                                  color: MetanoiaDesignSystem.textSecondary,
                                  size: 20,
                                ),
                                onSelected: (value) {
                                  switch (value) {
                                    case 'view':
                                      _viewReflection(r);
                                      break;
                                    case 'edit':
                                      _editReflection(r);
                                      break;
                                    case 'delete':
                                      _deleteReflection(r);
                                      break;
                                    case 'export':
                                      _exportReflection(r);
                                      break;
                                  }
                                },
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
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit,
                                          size: 20,
                                          color: MetanoiaDesignSystem.textOnLight,
                                        ),
                                        SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                        Text(
                                          'Edit',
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
                                          Icons.file_download,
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
            },
          ),
        ),
      ]),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isGradient = false,
  }) {
    return Container(
      decoration: MetanoiaDesignSystem.translucentCardDecoration,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
        child: Padding(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
          child: Row(
            children: [
              // Icon container
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                decoration: BoxDecoration(
                  color: isGradient ? null : iconBgColor,
                  gradient: isGradient
                      ? LinearGradient(
                          colors: [Colors.purple.shade400, Colors.blue.shade400],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              SizedBox(width: MetanoiaDesignSystem.spacingMD),
              
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: MetanoiaDesignSystem.titleSmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.medium,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingXS),
                    Text(
                      subtitle,
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Arrow icon
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
