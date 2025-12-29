import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../reflections/presentation/voice_note_flow_page.dart';
import '../reflections/presentation/widgets/document_source_selector.dart';
import '../reflections/presentation/reflection_from_document_page.dart';
import '../reflections/presentation/reflection_edit_page.dart';
import '../../services/api_service.dart';
import '../../core/logger.dart';
import '../../common/utils/text_validator.dart';
import '../collective_reflection/data/collective_reflection_repository.dart';
import '../collective_reflection/data/collective_reflection.dart';
import '../../core/design_system.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});
  
  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _isProcessing = false;
  bool _hasText = false;
  bool _isFocused = false;
  String? _lastInputText; // Track the last input to validate response
  
  List<CollectiveReflection> _recentCollectiveReflections = [];
  bool _isLoadingCollectiveReflections = false;
  
  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final hasText = _searchController.text.isNotEmpty;
      if (hasText != _hasText) {
        setState(() {
          _hasText = hasText;
        });
      }
    });
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus != _isFocused) {
        setState(() {
          _isFocused = _searchFocusNode.hasFocus;
        });
      }
    });
  }
  
  Future<void> _loadRecentCollectiveReflections() async {
    if (!mounted) return;
    setState(() {
      _isLoadingCollectiveReflections = true;
    });
    
    try {
      final repo = ref.read(collectiveReflectionRepositoryProvider);
      final allReflections = await repo.list();
      if (mounted) {
        setState(() {
          _recentCollectiveReflections = allReflections.take(3).toList(); // Show up to 3 most recent
          _isLoadingCollectiveReflections = false;
        });
      }
    } catch (e, stack) {
      Logger.error('Failed to load recent collective reflections', e, stack);
      if (mounted) {
        setState(() {
          _isLoadingCollectiveReflections = false;
        });
      }
    }
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
  
  Future<void> _createReflectionFromText(String text) async {
    final inputText = text.trim();
    if (inputText.isEmpty) return;
    
    // Clear any stale data first
    initialReflectionDataHolder.clear();
    
    // Store the input text to validate the response
    _lastInputText = inputText;
    
    setState(() {
      _isProcessing = true;
    });
    
    // Log the exact input we're working with
    Logger.info('=== CREATING REFLECTION FROM SEARCH BAR ===');
    Logger.info('Input text (exact): "$inputText"');
    Logger.info('Input text length: ${inputText.length}');
    Logger.info('Input text hash: ${inputText.hashCode}');
    
    // Always ensure we have the input text to use as fallback
    String finalTitle = inputText.length > 50 ? '${inputText.substring(0, 50)}...' : inputText;
    String finalReflection = inputText;
    List<String> finalTags = [];
    List<int>? finalDomains;
    
    // First, check if input text is meaningful
    final isInputMeaningful = TextValidator.isMeaningful(inputText);
    Logger.info('Input text meaningful check: $isInputMeaningful');
    
    // If input is not meaningful, skip AI and use input directly
    if (!isInputMeaningful) {
      Logger.info('Input text appears nonsensical, using input directly without AI processing');
      // Use input text as-is (already set above)
    } else {
      // Input is meaningful, try AI processing
      try {
        final apiService = ApiService();
        Logger.info('Creating reflection from text input: "$inputText"');
        
        // Try to get AI-structured response with timeout
        try {
          Logger.info('Calling structureTranscription API with input: "$inputText"');
          final structured = await apiService.structureTranscription(
            transcription: inputText,
          ).timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              Logger.warning('API call timed out after 30 seconds');
              throw TimeoutException('API call timed out');
            },
          );
          
          Logger.info('API Response received: $structured');
          
          // Handle both response formats:
          // 1. Firebase function returns: { success: true, reflection: { title, what, ... } }
          // 2. Backend server returns: { title, what, soWhat, ... }
          final reflectionData = (structured['reflection'] as Map<String, dynamic>?) ?? structured;
          
          Logger.info('Reflection data extracted: $reflectionData');
          
          // Extract values
          final title = reflectionData['title'] as String?;
          final what = reflectionData['what'] as String?;
          final soWhat = reflectionData['soWhat'] as String?;
          final nowWhat = reflectionData['nowWhat'] as String?;
          final tags = reflectionData['tags'] as List?;
          final suggestedDomains = reflectionData['suggestedDomains'] as List?;
          
          Logger.info('Parsed - title: "$title", what: "${what?.substring(0, what.length > 50 ? 50 : what.length)}..."');
          
          // CRITICAL: Verify this response is for the current input (not a cached/stale response)
          if (_lastInputText != inputText) {
            Logger.error('Input text changed during API call! Original: "$_lastInputText", Current: "$inputText"');
            Logger.warning('Rejecting response - input mismatch');
            // Use input text as-is (already set above)
          } else {
            // STRICT VALIDATION: Check if AI response actually relates to the input
            final responseIsRelevant = TextValidator.responseRelatesToInput(inputText, title, what);
            Logger.info('AI response relevance check: $responseIsRelevant');
            
            // Additional check: if the AI response doesn't contain any words from the input, reject it
            bool containsInputWords = false;
            if (what != null && inputText.isNotEmpty) {
              final inputWords = inputText.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 3).toSet();
              final whatLower = what.toLowerCase();
              containsInputWords = inputWords.any((word) => whatLower.contains(word));
              Logger.info('AI response contains input words: $containsInputWords');
            }
            
            // Check if the response is suspiciously similar to common medical cases (likely reused)
            bool looksGeneric = false;
            if (what != null && title != null) {
              final genericPatterns = [
                'amyloidosis',
                'diarrhea',
                'gastrointestinal',
                'systemic disease',
                'diagnosis of amyloidosis',
                'patient presenting with diarrhea',
              ];
              final combinedText = '${title} ${what}'.toLowerCase();
              // If input doesn't mention these but response does, it's likely generic
              final inputLower = inputText.toLowerCase();
              final mentionsGeneric = genericPatterns.any((pattern) => 
                combinedText.contains(pattern) && !inputLower.contains(pattern)
              );
              if (mentionsGeneric) {
                looksGeneric = true;
                Logger.warning('AI response contains generic medical terms not in input - likely reused content');
                Logger.warning('Generic pattern detected in: "$combinedText"');
              }
            }
            
            // Check if response is exactly the same as a known old reflection
            final knownOldTitles = [
              'Diagnosis of Amyloidosis in a Patient Presenting with Diarrhea',
            ];
            final isKnownOldReflection = knownOldTitles.contains(title);
            if (isKnownOldReflection) {
              Logger.error('AI returned a known old reflection! Title: "$title"');
              Logger.error('This is likely a cached/stale response. Rejecting.');
              looksGeneric = true;
            }
            
            if (!responseIsRelevant || !containsInputWords || looksGeneric) {
              Logger.warning('AI response appears generic/unrelated to input. Input: "$inputText", Response title: "$title", Response what: "${what?.substring(0, what.length > 100 ? 100 : what.length)}"');
              Logger.warning('Rejecting AI response and using input text directly');
              // Use input text as-is (already set above)
            } else {
            // Response is relevant, use AI-generated content
            // Use AI-generated content if available and different from input
            if (title != null && title.isNotEmpty && title != inputText) {
              finalTitle = title;
            }
            
            // Combine what, soWhat, and nowWhat
            final reflectionParts = <String>[];
            if (what != null && what.isNotEmpty && what != inputText) {
              reflectionParts.add(what);
            }
            if (soWhat != null && soWhat.isNotEmpty) {
              reflectionParts.add(soWhat);
            }
            if (nowWhat != null && nowWhat.isNotEmpty) {
              reflectionParts.add(nowWhat);
            }
            
            // Only use AI-structured content if it's different from input
            if (reflectionParts.isNotEmpty) {
              finalReflection = reflectionParts.join('\n\n');
            }
            
            if (tags != null) {
              finalTags = tags.cast<String>();
            }
            if (suggestedDomains != null) {
              finalDomains = suggestedDomains.cast<int>();
            }
            
              Logger.info('Using AI-generated title: "$finalTitle", reflection length: ${finalReflection.length}');
            }
          }
        } catch (e) {
          Logger.warning('API call failed, using input text directly: $e');
          // Continue with input text as fallback (already set above)
        }
      } catch (e, stack) {
        Logger.error('Failed to create reflection from text', e, stack);
        // Continue with input text as fallback
      }
    }
    
    // Final validation: Ensure we're using the correct input
    if (_lastInputText != inputText) {
      Logger.error('FINAL CHECK: Input text mismatch! Using original input instead of potentially stale data.');
      finalTitle = inputText.length > 50 ? '${inputText.substring(0, 50)}...' : inputText;
      finalReflection = inputText;
    }
    
    // Always set the data, even if API failed
    if (mounted) {
      // CRITICAL: Clear any existing data first to prevent stale data
      initialReflectionDataHolder.clear();
      Logger.info('Cleared any existing initial reflection data before setting new data');
      
      Logger.info('Setting initial reflection data - title: "$finalTitle", reflection preview: "${finalReflection.length > 100 ? finalReflection.substring(0, 100) : finalReflection}"');
      Logger.info('Input text used: "$inputText"');
      
      // Set the new data with timestamp
      initialReflectionDataHolder.setData(
        InitialReflectionData(
          title: finalTitle,
          what: finalReflection,
          soWhat: '',
          nowWhat: '',
          tags: finalTags,
          domains: finalDomains,
        ),
      );
      Logger.info('Initial reflection data set with timestamp: ${initialReflectionDataHolder.timestamp}');
      
      // Small delay to ensure data is set before navigation
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (mounted) {
        context.go('/reflections/new');
      }
    }
    
    if (mounted) {
      setState(() {
        _isProcessing = false;
        _searchController.clear();
        _lastInputText = null; // Clear after processing
      });
    }
  }
  
  void _showCreationOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0C2F37),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(
            color: const Color(0xFFF5F3F0).withValues(alpha: 0.2),
            width: 1,
          ),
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
            
            // Manual entry option
            _buildOption(
              context: sheetContext,
              icon: Icons.edit,
              title: 'Write Manually',
              subtitle: 'Type your reflection',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(sheetContext);
                context.go('/reflections/new');
              },
            ),
            const Divider(color: Color(0xFFF5F3F0), height: 1),
            
            // Voice note option
            _buildOption(
              context: sheetContext,
              icon: Icons.mic,
              title: 'Record Voice Note',
              subtitle: 'Speak and transcribe',
              color: Colors.red,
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
            const Divider(color: Color(0xFFF5F3F0), height: 1),
            
            // Document/Photo extraction option
            _buildOption(
              context: sheetContext,
              icon: Icons.auto_awesome,
              title: 'Extract from Document',
              subtitle: 'PDF, Word, Image, or Text',
              color: Colors.purple,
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
            const Divider(color: Color(0xFFF5F3F0), height: 1),
            
            // Metanoia reflection option
            _buildOption(
              context: sheetContext,
              icon: Icons.psychology,
              title: 'Metanoia Reflection',
              subtitle: 'Structured clinical reflection framework',
              color: Colors.teal,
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
  
  Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Color(0xFFF5F3F0)),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: const Color(0xFFF5F3F0).withValues(alpha: 0.7)),
      ),
      onTap: onTap,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    
    // Load recent collective reflections on first build
    if (!_isLoadingCollectiveReflections && _recentCollectiveReflections.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadRecentCollectiveReflections();
      });
    }
    
    // Update selected year when profile loads
    ref.listen(currentProfileProvider, (previous, next) {
      next.whenData((profile) {
        if (profile?.defaultYear != null) {
          ref.read(selectedYearProvider.notifier).setYear(profile!.defaultYear);
        }
      });
    });
    
    return GradientScaffold(
      appBar: AppBar(
        elevation: 0,
        actions: [
          // Profile menu with avatar
          profileAsync.when(
            data: (profile) => PopupMenuButton<String>(
              offset: const Offset(0, 50),
              color: Colors.white, // Ensure white background
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: profile?.displayName.isNotEmpty == true
                    ? Text(
                        profile!.displayName.split(' ').map((n) => n[0]).take(2).join().toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      )
                    : Icon(
                        Icons.person,
                        size: 20,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                ),
              ),
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'profile',
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      color: Color(0xFF0C2F37), // Force dark text color
                      fontSize: 16,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: Color(0xFF0C2F37), // Dark color for visibility
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              profile?.displayName ?? user?.email ?? 'User',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0C2F37), // Dark color for visibility
                                fontSize: 16,
                              ),
                            ),
                            if (user?.email != null)
                              Text(
                                user!.email!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF0C2F37), // Dark color for visibility
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'notifications',
                  textStyle: const TextStyle(color: Color(0xFF0C2F37)), // Force dark text
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications,
                        color: Color(0xFF0C2F37), // Dark color for visibility
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0C2F37), // Dark color for visibility
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'settings',
                  textStyle: const TextStyle(color: Color(0xFF0C2F37)), // Force dark text
                  child: Row(
                    children: [
                      const Icon(
                        Icons.settings,
                        color: Color(0xFF0C2F37), // Dark color for visibility
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Settings',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0C2F37), // Dark color for visibility
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'export',
                  textStyle: const TextStyle(color: Color(0xFF0C2F37)), // Force dark text
                  child: Row(
                    children: [
                      const Icon(
                        Icons.file_download,
                        color: Color(0xFF0C2F37), // Dark color for visibility
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Export',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0C2F37), // Dark color for visibility
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) async {
                if (value == 'profile') {
                  context.go('/profile');
                } else if (value == 'notifications') {
                  context.go('/notifications');
                } else if (value == 'settings') {
                  context.go('/settings');
                } else if (value == 'export') {
                  context.go('/export');
                } else if (value == 'logout') {
                  final authService = ref.read(authServiceProvider);
                  await authService.signOut();
                  if (context.mounted) {
                    context.go('/login');
                  }
                }
              },
            ),
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 20,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            error: (_, __) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 20,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Recent Collective Reflections Section
            if (!_isLoadingCollectiveReflections && _recentCollectiveReflections.isNotEmpty) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Collective Reflections',
                          style: MetanoiaDesignSystem.titleMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            fontWeight: MetanoiaDesignSystem.semiBold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/collective-reflection/saved'),
                          child: Text(
                            'View All',
                            style: TextStyle(color: Colors.blue.shade300),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _recentCollectiveReflections.length,
                        itemBuilder: (context, index) {
                          final cr = _recentCollectiveReflections[index];
                          return Container(
                            width: 200,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              child: InkWell(
                                onTap: () => context.go('/collective-reflection/saved'),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.people,
                                              color: Colors.blue,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              cr.title.length > 20
                                                  ? '${cr.title.substring(0, 20)}...'
                                                  : cr.title,
                                              style: const TextStyle(
                                                color: Color(0xFFF5F3F0),
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        cr.dateRange,
                                        style: TextStyle(
                                          color: const Color(0xFFF5F3F0).withValues(alpha: 0.7),
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${cr.reflectionCount} reflection${cr.reflectionCount == 1 ? '' : 's'}',
                                        style: TextStyle(
                                          color: const Color(0xFFF5F3F0).withValues(alpha: 0.6),
                                          fontSize: 11,
                                        ),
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
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
            // Center search bar vertically with greeting above
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Centered greeting
                      profileAsync.when(
                        data: (profile) {
                          String firstName = 'User';
                          if (profile != null && profile.displayName.isNotEmpty) {
                            firstName = profile.displayName.split(' ').first;
                          } else if (user?.email != null) {
                            firstName = user!.email!.split('@').first;
                          }
                          return Text(
                            'Hello, $firstName',
                            style: MetanoiaDesignSystem.headlineMedium.copyWith(
                              color: MetanoiaDesignSystem.textPrimary,
                              fontWeight: MetanoiaDesignSystem.semiBold,
                            ),
                            textAlign: TextAlign.center,
                          );
                        },
                        loading: () => CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                        error: (_, __) => Text(
                          'Hello, ${user?.email?.split('@').first ?? "User"}',
                          style: MetanoiaDesignSystem.headlineMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            fontWeight: MetanoiaDesignSystem.semiBold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: MetanoiaDesignSystem.spacingXXXL),
                      Container(
                        decoration: BoxDecoration(
                          color: MetanoiaDesignSystem.textPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusRound),
                          border: Border.all(
                            color: _isFocused
                                ? MetanoiaDesignSystem.textPrimary
                                : MetanoiaDesignSystem.borderDark,
                            width: _isFocused ? 2 : 1.5,
                          ),
                          boxShadow: MetanoiaDesignSystem.shadowLG,
                        ),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          enabled: !_isProcessing,
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                            letterSpacing: 0.3,
                          ),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Type to create a reflection with Metanoia...',
                            hintStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                            filled: false,
                            prefixIcon: _isProcessing
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Padding(
                                      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          MetanoiaDesignSystem.textPrimary,
                                        ),
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.psychology,
                                    color: MetanoiaDesignSystem.textSecondary,
                                    size: 20,
                                  ),
                            suffixIcon: _hasText && !_isProcessing
                                ? IconButton(
                                    icon: Icon(
                                      Icons.arrow_forward,
                                      color: MetanoiaDesignSystem.textPrimary,
                                      size: 20,
                                    ),
                                    onPressed: () => _createReflectionFromText(_searchController.text),
                                    tooltip: 'Create reflection',
                                  )
                                : !_isProcessing
                                    ? IconButton(
                                        icon: Icon(
                                          Icons.add,
                                          color: MetanoiaDesignSystem.textSecondary,
                                          size: 20,
                                        ),
                                        onPressed: () => _showCreationOptions(context),
                                        tooltip: 'More options',
                                      )
                                    : null,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: MetanoiaDesignSystem.spacingMD + 4,
                              vertical: MetanoiaDesignSystem.spacingMD,
                            ),
                          ),
                          onSubmitted: (value) {
                            if (value.trim().isNotEmpty && !_isProcessing) {
                              _createReflectionFromText(value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}
