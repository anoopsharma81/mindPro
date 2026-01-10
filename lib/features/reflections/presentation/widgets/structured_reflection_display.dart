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
    final sections = _parseSections(text);

    if (sections.isEmpty) {
      return _buildPlainContent(text);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }

  /// Parse sections using positional slicing to avoid truncation
  List<Widget> _parseSections(String text) {
    final headings = <_Heading>[
      _Heading(
        title: 'INPUT',
        regex: RegExp(r'(^|\n)\s*1\.\s*INPUT[:\s]*\n', caseSensitive: false, multiLine: true),
        icon: Icons.description,
        colors: const _SectionColors(
          gradientStart: Color(0xFF3B82F6),
          gradientEnd: Color(0xFF2563EB),
          border: Color(0xFF93C5FD),
          iconBg: Color(0xFF60A5FA),
        ),
      ),
      _Heading(
        title: 'PATTERN RECOGNITION',
        regex: RegExp(r'(^|\n)\s*2\.\s*PATTERN RECOGNITION[:\s]*\n', caseSensitive: false, multiLine: true),
        icon: Icons.remove_red_eye,
        colors: const _SectionColors(
          gradientStart: Color(0xFF8B5CF6),
          gradientEnd: Color(0xFF7C3AED),
          border: Color(0xFFC4B5FD),
          iconBg: Color(0xFFA78BFA),
        ),
      ),
      _Heading(
        title: 'ANALYTICAL REASONING',
        regex: RegExp(r'(^|\n)\s*3\.\s*ANALYTICAL REASONING[:\s]*\n', caseSensitive: false, multiLine: true),
        icon: Icons.psychology,
        colors: const _SectionColors(
          gradientStart: Color(0xFFF59E0B),
          gradientEnd: Color(0xFFEA580C),
          border: Color(0xFFFCD34D),
          iconBg: Color(0xFFFBBF24),
        ),
      ),
      _Heading(
        title: 'BIAS FILTER',
        regex: RegExp(r'(^|\n)\s*4\.\s*BIAS FILTER[:\s]*\n', caseSensitive: false, multiLine: true),
        icon: Icons.shield,
        colors: const _SectionColors(
          gradientStart: Color(0xFFF43F5E),
          gradientEnd: Color(0xFFDC2626),
          border: Color(0xFFFDA4AF),
          iconBg: Color(0xFFFB7185),
        ),
      ),
      _Heading(
        title: 'Clinical Decision:',
        regex: RegExp(r'(^|\n)\s*(5\.\s*OUTPUT|Clinical Decision:)\s*\n', caseSensitive: false, multiLine: true),
        icon: Icons.check_circle,
        colors: const _SectionColors(
          gradientStart: Color(0xFF10B981),
          gradientEnd: Color(0xFF16A34A),
          border: Color(0xFF6EE7B7),
          iconBg: Color(0xFF34D399),
        ),
      ),
      _Heading(
        title: 'Learning Points',
        regex: RegExp(r'(^|\n)\s*Learning Points?:\s*\n', caseSensitive: false, multiLine: true),
        icon: Icons.lightbulb,
        colors: const _SectionColors(
          gradientStart: Color(0xFF6366F1),
          gradientEnd: Color(0xFF4F46E5),
          border: Color(0xFFA5B4FC),
          iconBg: Color(0xFF818CF8),
        ),
      ),
    ];

    // Collect matches
    final matches = <_MatchInfo>[];
    for (final h in headings) {
      for (final m in h.regex.allMatches(text)) {
        matches.add(_MatchInfo(heading: h, match: m));
      }
    }
    if (matches.isEmpty) return [];

    // Sort by start position
    matches.sort((a, b) => a.match.start.compareTo(b.match.start));

    final widgets = <Widget>[];
    for (var i = 0; i < matches.length; i++) {
      final current = matches[i];
      final start = current.match.end;
      final end = i + 1 < matches.length ? matches[i + 1].match.start : text.length;
      final content = text.substring(start, end).trim();
      if (content.isEmpty) continue;

      widgets.add(_buildSection(
        current.heading.title,
        content,
        current.heading.icon,
        current.heading.colors.gradientStart,
        current.heading.colors.gradientEnd,
        current.heading.colors.border,
        current.heading.colors.iconBg,
      ));

      if (i != matches.length - 1) {
        widgets.add(SizedBox(height: MetanoiaDesignSystem.spacingMD));
      }
    }

    return widgets;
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
          _buildMultilineText(content),
        ],
      ),
    );
  }
  
  Widget _buildLearningPointsSection(String content) {
    return Container(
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
          _buildMultilineText(content),
        ],
      ),
    );
  }
  
  Widget _buildPlainContent(String content) {
    return Container(
      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      child: Text(
        content,
        style: MetanoiaDesignSystem.bodySmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
          height: 1.6,
        ),
        maxLines: null,
        softWrap: true,
        overflow: TextOverflow.visible,
      ),
    );
  }

  /// Render multi-line content as separate lines (paragraphs or bullets)
  Widget _buildMultilineText(String content) {
    final lines = content
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < lines.length; i++) ...[
          Text(
            lines[i],
            style: MetanoiaDesignSystem.bodySmall.copyWith(
              color: MetanoiaDesignSystem.textPrimary.withOpacity(0.95),
              height: 1.6,
            ),
            maxLines: null,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
          if (i != lines.length - 1)
            const SizedBox(height: 4), // small spacing between lines
        ],
      ],
    );
  }
}

class _Heading {
  final String title;
  final RegExp regex;
  final IconData icon;
  final _SectionColors colors;

  const _Heading({
    required this.title,
    required this.regex,
    required this.icon,
    required this.colors,
  });
}

class _SectionColors {
  final Color gradientStart;
  final Color gradientEnd;
  final Color border;
  final Color iconBg;

  const _SectionColors({
    required this.gradientStart,
    required this.gradientEnd,
    required this.border,
    required this.iconBg,
  });
}

class _MatchInfo {
  final _Heading heading;
  final RegExpMatch match;

  _MatchInfo({required this.heading, required this.match});
}


