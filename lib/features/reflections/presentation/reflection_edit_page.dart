import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../data/reflection_repository.dart';
import '../data/reflection.dart';
import '../../../common/widgets/gmc_domain_selector.dart';
import '../../../common/widgets/phi_warning_dialog.dart';
import '../../../common/widgets/help_tooltip.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
// import '../../../common/widgets/voice_input_field.dart'; // Temporarily disabled until flutter pub get
import '../../../common/utils/phi_detector.dart';
import '../../../services/api_service.dart';
import '../../../core/logger.dart';
import 'selfplay_runner.dart';
import 'reflection_templates.dart';
import 'widgets/audio_player_widget.dart';
import 'widgets/structured_reflection_display.dart';

/// Provider to hold initial reflection data for new reflections
class InitialReflectionData {
  final String? title;
  final String? what;
  final String? soWhat;
  final String? nowWhat;
  final List<String> tags;
  final List<int>? domains;
  
  InitialReflectionData({
    this.title,
    this.what,
    this.soWhat,
    this.nowWhat,
    this.tags = const [],
    this.domains,
  });
}

/// Simple holder for initial reflection data
class InitialReflectionDataHolder {
  InitialReflectionData? _data;
  int? _timestamp; // Track when data was set
  
  InitialReflectionData? get data => _data;
  int? get timestamp => _timestamp;
  
  void setData(InitialReflectionData? data) {
    _data = data;
    _timestamp = DateTime.now().millisecondsSinceEpoch;
  }
  
  void clear() {
    _data = null;
    _timestamp = null;
  }
  
  /// Check if data is stale (older than 5 seconds)
  bool isStale() {
    if (_timestamp == null) return true;
    final age = DateTime.now().millisecondsSinceEpoch - _timestamp!;
    return age > 5000; // 5 seconds
  }
}

final initialReflectionDataHolder = InitialReflectionDataHolder();

final initialReflectionDataProvider = Provider<InitialReflectionData?>((ref) {
  return initialReflectionDataHolder.data;
});

class ReflectionEditPage extends ConsumerStatefulWidget {
  final String? id;
  const ReflectionEditPage({super.key, this.id});
  @override ConsumerState<ReflectionEditPage> createState() => _ReflectionEditPageState();
}

class _ReflectionEditPageState extends ConsumerState<ReflectionEditPage> {
  final _title = TextEditingController();
  final _reflection = TextEditingController();
  List<int> _selectedDomains = [];
  Reflection? _model;

  bool _hasLoaded = false;
  Timer? _titleGenerationTimer;
  bool _isGeneratingTitle = false;
  bool _isEditingText = false; // Track if user clicked "Edit reflection" button
  
  Future<void> _load() async {
    if (widget.id != null) {
      // Loading existing reflection
      final repo = ref.read(reflectionRepositoryProvider);
      final m = await repo.get(widget.id!);
      if (m != null){
        _model = m;
        _title.text = m.title;
        // Combine what, soWhat, and nowWhat into single reflection field
        final reflectionParts = <String>[];
        if (m.what.isNotEmpty) reflectionParts.add(m.what);
        if (m.soWhat.isNotEmpty) reflectionParts.add(m.soWhat);
        if (m.nowWhat.isNotEmpty) reflectionParts.add(m.nowWhat);
        _reflection.text = reflectionParts.join('\n\n');
        _selectedDomains = m.domains ?? [];
        setState((){});
      }
    } else {
      // New reflection - check for initial data
      // CRITICAL: Read directly from holder (not provider) to avoid caching issues
      // CRITICAL: Clear any stale data first
      if (initialReflectionDataHolder.isStale()) {
        Logger.warning('Initial reflection data is stale, clearing it');
        initialReflectionDataHolder.clear();
      }
      
      // Read directly from holder to get fresh data (not from provider which caches)
      final initialData = initialReflectionDataHolder.data;
      final dataTimestamp = initialReflectionDataHolder.timestamp;
      
      if (initialData != null && dataTimestamp != null && !initialReflectionDataHolder.isStale()) {
        Logger.info('Loading initial reflection data - title: "${initialData.title}", what preview: "${(initialData.what?.length ?? 0) > 100 ? initialData.what?.substring(0, 100) : initialData.what}"');
        Logger.info('Data timestamp: $dataTimestamp');
        
        // IMMEDIATELY clear the data before using it to prevent race conditions
        final dataToUse = InitialReflectionData(
          title: initialData.title,
          what: initialData.what,
          soWhat: initialData.soWhat,
          nowWhat: initialData.nowWhat,
          tags: List<String>.from(initialData.tags),
          domains: initialData.domains != null ? List<int>.from(initialData.domains!) : null,
        );
        
        // Clear immediately to prevent reuse
        initialReflectionDataHolder.clear();
        Logger.info('Cleared initial reflection data BEFORE loading to prevent race conditions');
        
        _title.text = dataToUse.title ?? '';
        // Combine what, soWhat, and nowWhat into single reflection field
        final reflectionParts = <String>[];
        if (dataToUse.what?.isNotEmpty == true) reflectionParts.add(dataToUse.what!);
        if (dataToUse.soWhat?.isNotEmpty == true) reflectionParts.add(dataToUse.soWhat!);
        if (dataToUse.nowWhat?.isNotEmpty == true) reflectionParts.add(dataToUse.nowWhat!);
        _reflection.text = reflectionParts.join('\n\n');
        _selectedDomains = dataToUse.domains ?? [];
        setState((){});
      } else {
        if (initialData != null) {
          Logger.warning('Initial reflection data found but is stale or has no timestamp, ignoring it. Timestamp: $dataTimestamp');
          initialReflectionDataHolder.clear();
        } else {
          Logger.info('No initial reflection data found - starting with empty form');
        }
      }
    }
    _hasLoaded = true;
  }

  @override 
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoaded) {
      _load().then((_) {
        // Only set up listener for existing reflections (edit mode)
        // For new reflections, title is generated on save, not while typing
        if (mounted && widget.id != null) {
          _reflection.addListener(_onReflectionTextChanged);
        }
      });
    }
  }

  void _onReflectionTextChanged() {
    // Only for existing reflections: generate title if title field is empty and reflection has meaningful content
    // For new reflections, title is generated on save
    if (widget.id != null && _title.text.trim().isEmpty && _reflection.text.trim().length >= 20) {
      // Cancel previous timer
      _titleGenerationTimer?.cancel();
      
      // Set up debounced title generation (wait 1.5 seconds after user stops typing)
      _titleGenerationTimer = Timer(const Duration(milliseconds: 1500), () {
        _generateTitleFromText();
      });
    }
  }

  Future<void> _generateTitleFromText() async {
    if (_isGeneratingTitle || _reflection.text.trim().length < 20) return;
    
    // Don't generate if user has already entered a title
    if (_title.text.trim().isNotEmpty) return;
    
    setState(() {
      _isGeneratingTitle = true;
    });

    try {
      final apiService = ApiService();
      final generatedTitle = await apiService.generateTitle(
        text: _reflection.text.trim(),
      );
      
      // Only update title if it's still empty (user might have typed one while we were generating)
      if (mounted && _title.text.trim().isEmpty && generatedTitle.isNotEmpty) {
        setState(() {
          _title.text = generatedTitle;
        });
      }
    } catch (e) {
      // Silently fail - title generation is a nice-to-have feature
      // Don't show error to user as it's automatic
      debugPrint('Title generation failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingTitle = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleGenerationTimer?.cancel();
    // Only remove listener if it was added (for existing reflections)
    if (widget.id != null) {
      _reflection.removeListener(_onReflectionTextChanged);
    }
    _title.dispose();
    _reflection.dispose();
    super.dispose();
  }

  /// Generate a fallback title from text (first 8-12 words)
  String _generateFallbackTitle(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 'Untitled Reflection';
    
    final words = trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'Untitled Reflection';
    
    // Take first 8-12 words (prefer 10-12 if available, but take what we have)
    final wordCount = words.length >= 12 
        ? 12 
        : (words.length >= 8 
            ? words.length 
            : words.length); // Take all words if less than 8
    
    final titleWords = words.take(wordCount).join(' ');
    
    // Truncate to 60 chars and add ellipsis if needed
    if (titleWords.length > 60) {
      return '${titleWords.substring(0, 57)}...';
    }
    return titleWords;
  }

  /// Generate title from reflection text with fallback
  Future<String> _generateTitleWithFallback(String text) async {
    if (text.trim().isEmpty) {
      return 'Untitled Reflection';
    }
    
    try {
      final apiService = ApiService();
      final generatedTitle = await apiService.generateTitle(
        text: text.trim(),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          Logger.warning('Title generation timed out, using fallback');
          throw TimeoutException('Title generation timed out');
        },
      );
      
      if (generatedTitle.isNotEmpty && generatedTitle.trim().isNotEmpty) {
        Logger.info('Title generated successfully: "$generatedTitle"');
        return generatedTitle.trim();
      }
    } catch (e, stack) {
      Logger.warning('Title generation failed, using fallback: $e', stack);
    }
    
    // Fallback: use first 8-12 words
    final fallbackTitle = _generateFallbackTitle(text);
    Logger.info('Using fallback title: "$fallbackTitle"');
    return fallbackTitle;
  }

  Future<Reflection?> _save({bool navigateAway = true}) async {
    final reflectionText = _reflection.text.trim();
    
    if (reflectionText.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter some reflection text'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return null;
    }
    
    // Check for PHI before saving
    final combinedText = '${_title.text} ${reflectionText}';
    
    if (mounted && PhiDetector.containsPhi(combinedText)) {
      final canContinue = await PhiWarningDialog.show(context, combinedText);
      if (!canContinue) return null; // User chose to review text
    }
    
    final repo = ref.read(reflectionRepositoryProvider);
    final isNewReflection = _model == null;
    
    // For new reflections: generate title if not provided
    // For existing reflections: use provided title or existing title
    String finalTitle;
    if (isNewReflection) {
      // New reflection: generate title if empty
      if (_title.text.trim().isEmpty) {
        // Show loading indicator
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Generating title...'),
                ],
              ),
              duration: Duration(seconds: 2),
            ),
          );
        }
        
        finalTitle = await _generateTitleWithFallback(reflectionText);
      } else {
        // User provided a title
        finalTitle = _title.text.trim();
      }
    } else {
      // Existing reflection: use provided title or keep existing
      finalTitle = _title.text.trim().isNotEmpty 
          ? _title.text.trim() 
          : _model!.title;
    }

    Reflection? savedReflection;
    if (isNewReflection) {
      savedReflection = await repo.create(
        title: finalTitle,
        what: reflectionText,
        soWhat: '', // Empty - all content in 'what'
        nowWhat: '', // Empty - all content in 'what'
        tags: const [], // No tags field in UI anymore
        domains: _selectedDomains.isEmpty ? null : _selectedDomains,
      );
      // Update _model so we can reload if needed
      _model = savedReflection;
    } else {
      final m = _model!.copyWith(
        title: finalTitle,
        what: reflectionText,
        soWhat: '', // Empty - all content in 'what'
        nowWhat: '', // Empty - all content in 'what'
        tags: const [], // Preserve existing tags or empty
        domains: _selectedDomains.isEmpty ? null : _selectedDomains,
      );
      savedReflection = await repo.update(m.id, m);
      _model = savedReflection;
    }
    
    if (navigateAway && mounted) {
      context.go('/reflections');
    }
    
    return savedReflection;
  }

  Future<void> _delete() async {
    if (_model == null) return;
    
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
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
          'Are you sure you want to delete "${_model!.title}"?\n\nThis action cannot be undone.',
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
    );
    
    if (confirmed != true || !mounted) return;
    
    try {
      final repo = ref.read(reflectionRepositoryProvider);
      await repo.remove(_model!.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reflection deleted'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/reflections');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete reflection: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  void _exitWithoutSaving() {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Exit without saving?',
          style: TextStyle(color: Colors.black),
        ),
        content: const Text(
          'Any unsaved changes will be lost.',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.black),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              context.go('/reflections'); // Exit page
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.black, // Black text as requested
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  Future<void> _openSelfPlay() async {
    // Validate we have content
    final reflectionText = _reflection.text.trim();
    if (reflectionText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add reflection text before improving'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    // For new reflections, ensure we have a title (generate if needed)
    final isNewReflection = _model == null;
    if (isNewReflection && _title.text.trim().isEmpty) {
      // Generate title first
      setState(() => _isGeneratingTitle = true);
      try {
        final generatedTitle = await _generateTitleWithFallback(reflectionText);
        setState(() {
          _title.text = generatedTitle;
          _isGeneratingTitle = false;
        });
      } catch (e) {
        setState(() => _isGeneratingTitle = false);
        // Use fallback title
        _title.text = _generateFallbackTitle(reflectionText);
      }
    }
    
    // Save current state first (creates reflection if new, updates if existing)
    // Don't navigate away - we want to stay on this page
    final savedReflection = await _save(navigateAway: false);
    
    if (savedReflection == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save reflection for improvement'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    if (mounted) {
      // Navigate to self-play runner
      final improved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => SelfPlayRunner(
            reflectionId: savedReflection.id,
            reflection: savedReflection,
          ),
        ),
      );
      
      // Reload if improved
      if (improved == true && mounted) {
        await _load();
      }
    }
  }
  
  Future<void> _applyTemplate() async {
    final template = await TemplatePickerDialog.show(context);
    if (template != null && mounted) {
      setState(() {
        // Combine all template prompts into single reflection field
        final reflectionParts = <String>[];
        if (template.whatPrompt.isNotEmpty) reflectionParts.add(template.whatPrompt);
        if (template.soWhatPrompt.isNotEmpty) reflectionParts.add(template.soWhatPrompt);
        if (template.nowWhatPrompt.isNotEmpty) reflectionParts.add(template.nowWhatPrompt);
        _reflection.text = reflectionParts.join('\n\n');
        if (template.suggestedDomains.isNotEmpty) {
          _selectedDomains = List.from(template.suggestedDomains);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Applied "${template.title}" template')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.id != null;
    // Show button whenever there's content, not just when saved
    // For new reflections, only need reflection text (title is auto-generated)
    // For existing reflections, need both title and reflection text
    final canRunSelfPlay = isEdit 
        ? (_title.text.isNotEmpty && _reflection.text.isNotEmpty)
        : _reflection.text.isNotEmpty;
    
    return GradientScaffold(
      appBar: AppBar(
        title: Text(isEdit? 'Edit Reflection' : 'New Reflection'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/reflections'),
        ),
        actions: [
          if (!isEdit)
            IconButton(
              onPressed: _applyTemplate,
              icon: const Icon(Icons.auto_stories),
              tooltip: 'Use template',
            ),
          HelpButton(
            title: 'Reflection Guide',
            content: 'Write your reflection in the text box below. You can include:\n\n'
                '• What happened (objective description)\n'
                '• Your thoughts and analysis\n'
                '• Learning points and significance\n'
                '• Actions for future practice\n\n'
                'Select GMC domains to show which areas of practice this reflection addresses.',
            tips: [
              'Avoid patient identifiers - use "a patient" or age ranges',
              'Focus on your learning, not the clinical details',
              'Be specific about actions you\'ll take',
            ],
          ),
          if (canRunSelfPlay)
            IconButton(
              onPressed: _openSelfPlay,
              icon: const Icon(Icons.auto_awesome),
              tooltip: 'Improve with Metanoia',
            ),
          if (isEdit)
            IconButton(
              onPressed: () => context.go('/reflections/${widget.id}/learning-loop'),
              icon: const Icon(Icons.psychology),
              tooltip: 'Learning Loop',
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            tooltip: 'More options',
            onSelected: (value) {
              switch (value) {
                case 'exit':
                  _exitWithoutSaving();
                  break;
                case 'delete':
                  if (isEdit) _delete();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'exit',
                child: Row(
                  children: [
                    const Icon(
                      Icons.exit_to_app,
                      size: 20,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Exit without saving',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isEdit)
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete, size: 20, color: Colors.red),
                      const SizedBox(width: 12),
                      const Text(
                        'Delete reflection',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Audio player if audio exists
          if (_model?.audioUrl != null) ...[
            AudioPlayerWidget(
              audioUrl: _model!.audioUrl!,
              duration: _model!.audioDurationSeconds,
            ),
            const SizedBox(height: 16),
            // Transcription info
            if (_model!.transcriptionText != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF334155).withOpacity(0.2), // slate-700/20
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF94A3B8).withOpacity(0.3), // slate-400/30
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.mic, size: 16, color: Colors.white.withOpacity(0.7)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Voice Note • ${_model!.transcriptionMethod ?? "transcribed"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
          // Date and time information
          if (_model != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF334155).withOpacity(0.2), // slate-700/20
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF94A3B8).withOpacity(0.3), // slate-400/30
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.white.withOpacity(0.7)),
                      const SizedBox(width: 8),
                      Text(
                        'Created: ${DateFormat('MMM d, yyyy').format(_model!.createdAt)} at ${DateFormat('h:mm a').format(_model!.createdAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  if (_model!.updatedAt != _model!.createdAt) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.update, size: 16, color: Colors.white.withOpacity(0.7)),
                        const SizedBox(width: 8),
                        Text(
                          'Updated: ${DateFormat('MMM d, yyyy').format(_model!.updatedAt)} at ${DateFormat('h:mm a').format(_model!.updatedAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Only show title field when editing existing reflection
          // For new reflections, title is auto-generated on save
          if (isEdit) ...[
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            // For new reflections, show info that title will be auto-generated
            if (_reflection.text.trim().isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Title will be generated automatically from your reflection',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
          
          // Your reflection section
          Text(
            'Your reflection',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          
          // Show structured display if content exists and is saved, and user hasn't clicked edit
          if (isEdit && _reflection.text.trim().isNotEmpty && !_isEditingText) ...[
            StructuredReflectionDisplay(
              content: _reflection.text,
            ),
            const SizedBox(height: 12),
            // Edit button to switch to text field
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isEditingText = true; // Show text field
                });
              },
              icon: const Icon(Icons.edit, color: Colors.white70),
              label: const Text(
                'Edit reflection',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
          
          // Text field for editing (always shown for new reflections, or when editing, or when user clicked edit button)
          if (!isEdit || _reflection.text.trim().isEmpty || _isEditingText)
            TextField(
              controller: _reflection,
              decoration: const InputDecoration(
                labelText: 'Your reflection',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 15,
              minLines: 10,
            ),
          const SizedBox(height: 16),
          
          GmcDomainSelector(
            selectedDomains: _selectedDomains,
            onChanged: (domains) {
              setState(() {
                _selectedDomains = domains;
              });
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
          if (canRunSelfPlay) ...[
            const SizedBox(height: 12),
            // AI Improvement Button
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _openSelfPlay,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Improve with Metanoia',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16), // Bottom padding for scroll
        ],
        ),
      ),
    );
  }
}
