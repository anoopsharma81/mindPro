import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../data/reflection_repository.dart';
import '../data/reflection.dart';
import '../../../common/widgets/gmc_domain_selector.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../features/auth/auth_provider.dart';
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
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

  void _showCreateOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(sheetContext).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create Reflection',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFF5F3F0),
              ),
            ),
            const SizedBox(height: 16),
            
            // Manual option
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.edit, color: Colors.blue.shade700),
              ),
              title: const Text(
                'Write Manually',
                style: TextStyle(
                  color: Color(0xFFF5F3F0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Type your reflection',
                style: TextStyle(
                  color: const Color(0xFFF5F3F0).withValues(alpha: 0.7),
                ),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                context.go('/reflections/new');
              },
            ),
            const Divider(),
            
            // Voice note option
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.mic, color: Colors.red.shade700),
              ),
              title: const Text(
                'Record Voice Note',
                style: TextStyle(
                  color: Color(0xFFF5F3F0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Speak and transcribe',
                style: TextStyle(
                  color: const Color(0xFFF5F3F0).withValues(alpha: 0.7),
                ),
              ),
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
            const Divider(),
            
            // AI Document extraction option
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade400, Colors.blue.shade400],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
              title: const Text(
                'Extract from Document',
                style: TextStyle(
                  color: Color(0xFFF5F3F0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Metanoia extracts from any file type',
                style: TextStyle(
                  color: const Color(0xFFF5F3F0).withValues(alpha: 0.7),
                ),
              ),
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
            const Divider(),
            
            // Metanoia reflection option
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.psychology, color: Colors.teal.shade700),
              ),
              title: const Text(
                'Metanoia Reflection',
                style: TextStyle(
                  color: Color(0xFFF5F3F0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Structured clinical reflection framework',
                style: TextStyle(
                  color: const Color(0xFFF5F3F0).withValues(alpha: 0.7),
                ),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                context.go('/metanoia/new');
              },
            ),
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
      appBar: AppBar(
        title: Text(
          'Reflections',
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
            icon: Icon(
              Icons.add,
              color: MetanoiaDesignSystem.textOnLight,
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
                    child: ListTile(
                      title: Text(
                        r.title,
                        style: const TextStyle(color: Color(0xFFF5F3F0)),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date and time display
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: const Color(0xFFF5F3F0).withOpacity(0.6),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isToday ? 'Today at $createdTime' : '$createdDate at $createdTime',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFFF5F3F0).withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                          if (r.tags.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              r.tags.join(', '),
                              style: TextStyle(color: const Color(0xFFF5F3F0).withOpacity(0.8)),
                            ),
                          ],
                          if (r.domains != null && r.domains!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            GmcDomainChips(domains: r.domains!, compact: true),
                          ],
                          if (r.score != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Score: ${(r.score! * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFF5F3F0),
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: r.hasRating 
                        ? Text(
                            r.ratingDisplay,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFFF5F3F0),
                            ),
                          )
                        : null,
                      onTap: ()=>context.go('/reflections/${r.id}'),
                    ),
                  );
            },
          ),
        ),
      ]),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}
