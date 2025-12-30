import 'package:flutter/material.dart';
import '../../../../core/design_system.dart';

/// A reusable widget that displays reflection content in a structured format
/// with glassmorphism effect and color-coded sections matching the Metanoia pattern.
/// 
/// This widget parses reflection text to identify and display structured sections:
/// - INPUT (Blue)
/// - PATTERN RECOGNITION (Purple)
/// - ANALYTICAL REASONING (Amber/Orange)
/// - BIAS FILTER (Rose/Red)
/// - CLINICAL DECISION (Emerald/Green)
/// - LEARNING POINTS (Indigo)
/// 
/// If the text doesn't contain these sections, it displays the content as-is.
class StructuredReflectionDisplay extends StatelessWidget {
  final String content;
  final bool showTitle;
  final String? title;
  
  const StructuredReflectionDisplay({
    super.key,
    required this.content,
    this.showTitle = false,
    this.title,
  });
  
  @override
  Widget build(BuildContext context) {
    // Check if content has structured sections
    final hasStructure = _hasStructuredSections(content);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, // Size to fit children
      children: [
        if (showTitle && title != null) ...[
          Text(
            title!,
            style: MetanoiaDesignSystem.titleMedium.copyWith(
              color: MetanoiaDesignSystem.textPrimary,
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingLG),
        ],
        
        if (hasStructure)
          _buildStructuredContent(content)
        else
          _buildPlainContent(content),
      ],
    );
  }
  
  bool _hasStructuredSections(String text) {
    // Check for any of the structured section markers
    final patterns = [
      RegExp(r'1\.\s*INPUT', caseSensitive: false),
      RegExp(r'2\.\s*PATTERN RECOGNITION', caseSensitive: false),
      RegExp(r'3\.\s*ANALYTICAL REASONING', caseSensitive: false),
      RegExp(r'4\.\s*BIAS FILTER', caseSensitive: false),
      RegExp(r'Clinical Decision:', caseSensitive: false),
      RegExp(r'Learning Points?:', caseSensitive: false),
    ];
    
    return patterns.any((pattern) => pattern.hasMatch(text));
  }
  
  Widget _buildStructuredContent(String text) {
    final sections = <Widget>[];
    
    // Parse sections using regex patterns
    final inputMatch = RegExp(
      r'1\.\s*INPUT[:\s]*\n+(.*?)(?=\n\s*2\.\s*PATTERN|$)', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    final patternMatch = RegExp(
      r'2\.\s*PATTERN RECOGNITION[:\s]*\n+(.*?)(?=\n\s*3\.\s*ANALYTICAL|$)', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    final analyticalMatch = RegExp(
      r'3\.\s*ANALYTICAL REASONING[:\s]*\n+(.*?)(?=\n\s*4\.\s*BIAS|$)', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    final biasMatch = RegExp(
      r'4\.\s*BIAS FILTER[:\s]*\n+(.*?)(?=\n\s*5\.\s*OUTPUT|Clinical Decision|Learning Points|$)', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    final clinicalMatch = RegExp(
      r'(?:5\.\s*OUTPUT|Clinical Decision:)[:\s]*\n+(.*?)(?=\n\s*Learning Points|$)', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    final learningMatch = RegExp(
      r'Learning Points?:[:\s]*\n+(.*?)$', 
      caseSensitive: false, multiLine: true, dotAll: true,
    ).firstMatch(text);
    
    // Build sections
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
    
    // If no sections found but has learning points, show plain content first
    if (sections.isEmpty && learningMatch != null) {
      final mainContent = text.substring(0, learningMatch.start).trim();
      if (mainContent.isNotEmpty) {
        sections.add(_buildPlainContent(mainContent));
        sections.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
      }
    }
    
    // Add Learning Points section
    if (learningMatch != null) {
      final learningPoints = learningMatch.group(1)?.trim() ?? '';
      sections.add(_buildLearningPointsSection(learningPoints));
    }
    
    // If no sections were built at all, show plain content
    if (sections.isEmpty) {
      return _buildPlainContent(text);
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, // Size to fit children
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
    // Debug: Print content length
    print('Building section "$title" with content length: ${content.length}');
    print('Content preview: ${content.substring(0, content.length > 100 ? 100 : content.length)}...');
    
    return Container(
      width: double.infinity, // Take full width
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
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
          LayoutBuilder(
            builder: (context, constraints) {
              print('LayoutBuilder constraints for "$title": ${constraints.maxWidth} x ${constraints.maxHeight}');
              return Container(
                width: constraints.maxWidth,
                child: Text(
                  content,
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
                    height: 1.6,
                  ),
                  textAlign: TextAlign.left,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildLearningPointsSection(String content) {
    return Container(
      width: double.infinity, // Take full width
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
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
          LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                width: constraints.maxWidth,
                child: Text(
                  content,
                  style: MetanoiaDesignSystem.bodySmall.copyWith(
                    color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
                    height: 1.6,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlainContent(String content) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: constraints.maxWidth,
            child: Text(
              content,
              style: MetanoiaDesignSystem.bodySmall.copyWith(
                color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
                height: 1.6,
              ),
            ),
          );
        },
      ),
    );
  }
}


