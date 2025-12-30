import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_service.dart';
import '../../../features/auth/auth_provider.dart';
import '../../../common/widgets/rating_widget.dart';
import '../../../core/logger.dart';
import '../../../core/design_system.dart';
import '../data/reflection.dart';
import '../data/reflection_repository.dart';
import '../../../shared/widgets/gradient_scaffold.dart';

/// Self-play runner for AI-powered reflection improvement
class SelfPlayRunner extends ConsumerStatefulWidget {
  final String reflectionId;
  final Reflection reflection;
  
  const SelfPlayRunner({
    super.key,
    required this.reflectionId,
    required this.reflection,
  });
  
  @override
  ConsumerState<SelfPlayRunner> createState() => _SelfPlayRunnerState();
}

class _SelfPlayRunnerState extends ConsumerState<SelfPlayRunner> {
  final ApiService _apiService = ApiService();
  bool _isRunning = false;
  bool _isComplete = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;
  int _iterations = 1; // Reduced from 3 for faster results
  int? _userRating;
  
  Future<void> _runSelfPlay() async {
    setState(() {
      _isRunning = true;
      _errorMessage = null;
      _result = null;
    });
    
    try {
      final year = ref.read(selectedYearProvider);
      
      // Build context from reflection
      final context = '''
Title: ${widget.reflection.title}

What happened: ${widget.reflection.what}

So what (analysis): ${widget.reflection.soWhat}

Now what (action): ${widget.reflection.nowWhat}
''';
      
      // Call self-play API
      final response = await _apiService.runSelfPlay(
        year: year,
        title: widget.reflection.title,
        context: context,
        iterations: _iterations,
      );
      
      setState(() {
        _result = response;
        _isComplete = true;
      });
      
      Logger.info('Self-play complete for reflection: ${widget.reflectionId}');
    } catch (e, stack) {
      Logger.error('Self-play failed', e, stack);
      setState(() {
        _errorMessage = 'Metanoia improvement failed. Please try again or continue without Metanoia assistance.\n\nError: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isRunning = false;
      });
    }
  }
  
  Future<void> _acceptAndSave() async {
    if (_result == null) return;
    
    try {
      final repo = ref.read(reflectionRepositoryProvider);
      
      // Get improved text from backend response
      final improvedText = _result!['improved'] as String? ?? '';
      
      // Parse improved text into What/So What/Now What sections
      // For now, just put all improved text in "what" field
      // TODO: Parse structured output
      
      // Update reflection with AI-improved text
      final updated = widget.reflection.copyWith(
        what: improvedText, // Put improved text in "what" field
        score: (_result!['score'] as num?)?.toDouble(),
        iterations: _result!['history'] as List<Map<String, dynamic>>?,
        rating: _userRating,
      );
      
      await repo.update(widget.reflectionId, updated);
      
      // Submit rating if provided
      if (_userRating != null) {
        final year = ref.read(selectedYearProvider);
        await _apiService.reinforceReflection(
          year: year,
          rid: widget.reflectionId,
          rating: _userRating!,
        );
        Logger.info('Rating submitted: $_userRating');
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Metanoia improvements saved successfully!')),
        );
        Navigator.of(context).pop(true); // Return to reflection editor
      }
    } catch (e, stack) {
      Logger.error('Failed to save AI improvements', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: ${e.toString()}')),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Metanoia Reflection Improvement',
          style: MetanoiaDesignSystem.titleMedium.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instructions
            if (!_isComplete)
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                decoration: MetanoiaDesignSystem.translucentCardDecoration.copyWith(
                  color: Colors.white.withOpacity(0.15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: MetanoiaDesignSystem.textPrimary),
                        SizedBox(width: MetanoiaDesignSystem.spacingSM),
                        Text(
                          'Metanoia Assistant',
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    Text(
                      'Metanoia will review your reflection and suggest improvements through iterative refinement. This helps enhance clarity, depth, and learning outcomes.',
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: MetanoiaDesignSystem.spacingLG),
            
            // Iterations selector
            if (!_isComplete) ...[
              Text(
                'Number of iterations',
                style: MetanoiaDesignSystem.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: MetanoiaDesignSystem.textPrimary,
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingSM),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _iterations.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: '$_iterations iterations',
                      activeColor: MetanoiaDesignSystem.accentTeal,
                      onChanged: _isRunning ? null : (value) {
                        setState(() {
                          _iterations = value.toInt();
                        });
                      },
                    ),
                  ),
                  Text(
                    '$_iterations',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingXL),
            ],
            
            // Run button
            if (!_isComplete)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isRunning ? null : _runSelfPlay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MetanoiaDesignSystem.accentTeal,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: MetanoiaDesignSystem.spacingMD,
                      horizontal: MetanoiaDesignSystem.spacingLG,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                    ),
                  ),
                  icon: _isRunning
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.psychology),
                  label: Text(
                    _isRunning ? 'Running Metanoia...' : 'Improve with Metanoia',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            
            // Error message
            if (_errorMessage != null) ...[
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: MetanoiaDesignSystem.spacingSM),
                        Expanded(
                          child: Text(
                            'Error',
                            style: MetanoiaDesignSystem.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: MetanoiaDesignSystem.textPrimary),
                          onPressed: () {
                            setState(() {
                              _errorMessage = null;
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Dismiss',
                        ),
                      ],
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingSM),
                    Text(
                      _errorMessage!,
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Results
            if (_isComplete && _result != null) ...[
              // BEFORE (Original) Section
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A7B87).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• BEFORE (original)',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingMD),
                    Text(
                      '''${widget.reflection.what}
${widget.reflection.soWhat.isNotEmpty ? '\n${widget.reflection.soWhat}' : ''}${widget.reflection.nowWhat.isNotEmpty ? '\n${widget.reflection.nowWhat}' : ''}'''.trim(),
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingLG),
              
              // AFTER (Metanoia Improved) Section
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D6A7A).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• AFTER (Metanoia Improved)',
                      style: MetanoiaDesignSystem.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: MetanoiaDesignSystem.textPrimary,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingLG),
                    
                    // Parse and display improved sections
                    Builder(
                      builder: (context) {
                        final improvedText = _result!['improved'] as String;
                        return _buildImprovedSections(improvedText);
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingXL),
              
              // Rating widget
              RatingWidget(
                currentRating: _userRating,
                onRatingChanged: (rating) {
                  setState(() {
                    _userRating = rating;
                  });
                },
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingXL),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      icon: const Icon(Icons.close),
                      label: const Text('Reject Changes'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MetanoiaDesignSystem.textPrimary,
                        side: BorderSide(
                          color: MetanoiaDesignSystem.textPrimary.withOpacity(0.3),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingMD),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _acceptAndSave,
                      icon: const Icon(Icons.check),
                      label: const Text('Accept & Save'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MetanoiaDesignSystem.accentTeal,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: MetanoiaDesignSystem.spacingMD,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildImprovedSections(String improvedText) {
    // Parse the improved text to extract sections
    final sections = <Widget>[];
    
    // Try to identify structured sections (INPUT, PATTERN RECOGNITION, etc.)
    final inputMatch = RegExp(r'1\.\s*INPUT[:\s]+(.*?)(?=2\.\s*PATTERN|$)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    final patternMatch = RegExp(r'2\.\s*PATTERN RECOGNITION[:\s]+(.*?)(?=3\.\s*ANALYTICAL|$)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    final analyticalMatch = RegExp(r'3\.\s*ANALYTICAL REASONING[:\s]+(.*?)(?=4\.\s*BIAS|$)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    final biasMatch = RegExp(r'4\.\s*BIAS FILTER[:\s]+(.*?)(?=5\.\s*OUTPUT|Learning Points|Clinical Decision|$)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    final clinicalMatch = RegExp(r'Clinical Decision:[:\s]+(.*?)(?=Learning Points|$)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    final learningMatch = RegExp(r'Learning Points?:[:\s]+((?:(?:•|-|\d+\.)\s+[^\n]+\n?)+)', 
      caseSensitive: false, multiLine: true, dotAll: true).firstMatch(improvedText);
    
    if (inputMatch != null) {
      sections.add(_buildSection(
        'INPUT',
        inputMatch.group(1)?.trim() ?? '',
        Icons.description,
        const Color(0xFF3B82F6), // Blue 500
        const Color(0xFF2563EB), // Blue 600
        const Color(0xFF93C5FD), // Blue 300
        const Color(0xFF60A5FA), // Blue 400
      ));
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
    }
    
    if (patternMatch != null) {
      sections.add(_buildSection(
        'PATTERN RECOGNITION',
        patternMatch.group(1)?.trim() ?? '',
        Icons.remove_red_eye,
        const Color(0xFF8B5CF6), // Purple 500
        const Color(0xFF7C3AED), // Purple 600
        const Color(0xFFC4B5FD), // Purple 300
        const Color(0xFFA78BFA), // Purple 400
      ));
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
    }
    
    if (analyticalMatch != null) {
      sections.add(_buildSection(
        'ANALYTICAL REASONING',
        analyticalMatch.group(1)?.trim() ?? '',
        Icons.psychology,
        const Color(0xFFF59E0B), // Amber 500
        const Color(0xFFEA580C), // Orange 600
        const Color(0xFFFCD34D), // Amber 300
        const Color(0xFFFBBF24), // Amber 400
      ));
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
    }
    
    if (biasMatch != null) {
      sections.add(_buildSection(
        'BIAS FILTER',
        biasMatch.group(1)?.trim() ?? '',
        Icons.shield,
        const Color(0xFFF43F5E), // Rose 500
        const Color(0xFFDC2626), // Red 600
        const Color(0xFFFDA4AF), // Rose 300
        const Color(0xFFFB7185), // Rose 400
      ));
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
    }
    
    if (clinicalMatch != null) {
      sections.add(_buildSection(
        'Clinical Decision:',
        clinicalMatch.group(1)?.trim() ?? '',
        Icons.check_circle,
        const Color(0xFF10B981), // Emerald 500
        const Color(0xFF16A34A), // Green 600
        const Color(0xFF6EE7B7), // Emerald 300
        const Color(0xFF34D399), // Emerald 400
      ));
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
    }
    
    // If no structured sections found, show entire improved text
    if (sections.isEmpty) {
      final mainContent = learningMatch != null 
        ? improvedText.substring(0, learningMatch.start).trim()
        : improvedText;
      
      sections.add(
        Text(
          mainContent,
          style: MetanoiaDesignSystem.bodySmall.copyWith(
            color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
            height: 1.6,
          ),
        ),
      );
    }
    
    // Add Learning Points section
    if (learningMatch != null) {
      final learningPoints = learningMatch.group(1)?.trim() ?? '';
      sections.add(SizedBox(height: MetanoiaDesignSystem.spacingLG));
      sections.add(
        Container(
          padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF6366F1).withOpacity(0.2), // Indigo 500
                const Color(0xFF4F46E5).withOpacity(0.2), // Indigo 600
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
            border: Border.all(
              color: const Color(0xFFA5B4FC).withOpacity(0.3), // Indigo 300
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                    decoration: BoxDecoration(
                      color: const Color(0xFF818CF8).withOpacity(0.3), // Indigo 400
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                    ),
                    child: const Icon(
                      Icons.lightbulb,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: MetanoiaDesignSystem.spacingSM),
                  Text(
                    'Learning Points',
                    style: MetanoiaDesignSystem.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: MetanoiaDesignSystem.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: MetanoiaDesignSystem.spacingMD),
              Text(
                learningPoints,
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }
  
  Widget _buildSection(
    String title,
    String content,
    IconData icon,
    Color gradientStart,
    Color gradientEnd,
    Color borderColor,
    Color iconBgColor,
  ) {
    return Container(
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingMD),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            gradientStart.withOpacity(0.2),
            gradientEnd.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        border: Border.all(
          color: borderColor.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(MetanoiaDesignSystem.spacingSM),
                decoration: BoxDecoration(
                  color: iconBgColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: MetanoiaDesignSystem.spacingSM),
              Expanded(
                child: Text(
                  title,
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: MetanoiaDesignSystem.textPrimary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          Text(
            content,
            style: MetanoiaDesignSystem.bodySmall.copyWith(
              color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}


