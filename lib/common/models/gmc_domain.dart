import 'package:flutter/material.dart';

/// GMC Good Medical Practice Domains
/// Reference: https://www.gmc-uk.org/ethical-guidance/ethical-guidance-for-doctors/good-medical-practice
enum GmcDomain {
  knowledge(1, 'Knowledge, Skills and Performance', 'Develop and maintain your professional performance'),
  safety(2, 'Safety and Quality', 'Apply knowledge and experience to practice'),
  communication(3, 'Communication, Partnership and Teamwork', 'Communicate effectively'),
  trust(4, 'Maintaining Trust', 'Treat patients and colleagues fairly and without discrimination');

  const GmcDomain(this.number, this.title, this.description);
  
  final int number;
  final String title;
  final String description;
  
  /// Get domain by number (1-4)
  static GmcDomain fromNumber(int number) {
    return GmcDomain.values.firstWhere(
      (d) => d.number == number,
      orElse: () => GmcDomain.knowledge,
    );
  }
  
  /// Get display name with number
  String get displayName => '$number. $title';
  
  /// Get short name
  String get shortName {
    switch (this) {
      case GmcDomain.knowledge:
        return 'Knowledge & Skills';
      case GmcDomain.safety:
        return 'Safety & Quality';
      case GmcDomain.communication:
        return 'Communication';
      case GmcDomain.trust:
        return 'Maintaining Trust';
    }
  }
  
  /// Get primary domain color for UI
  Color get color {
    switch (this) {
      case GmcDomain.communication:
        return const Color(0xFF3B82F6); // Blue 500
      case GmcDomain.safety:
        return const Color(0xFFEF4444); // Red 500
      case GmcDomain.knowledge:
        return const Color(0xFF8B5CF6); // Violet 500
      case GmcDomain.trust:
        return const Color(0xFF10B981); // Emerald 500
    }
  }
  
  /// Get light variant color
  Color get lightColor {
    switch (this) {
      case GmcDomain.communication:
        return const Color(0xFF60A5FA); // Blue 400
      case GmcDomain.safety:
        return const Color(0xFFF87171); // Red 400
      case GmcDomain.knowledge:
        return const Color(0xFFA78BFA); // Violet 400
      case GmcDomain.trust:
        return const Color(0xFF34D399); // Emerald 400
    }
  }
  
  /// Get background color with opacity (rgba with 0.15 opacity)
  Color get backgroundColor {
    switch (this) {
      case GmcDomain.communication:
        return const Color(0x263B82F6); // rgba(59, 130, 246, 0.15)
      case GmcDomain.safety:
        return const Color(0x26EF4444); // rgba(239, 68, 68, 0.15)
      case GmcDomain.knowledge:
        return const Color(0x268B5CF6); // rgba(139, 92, 246, 0.15)
      case GmcDomain.trust:
        return const Color(0x2610B981); // rgba(16, 185, 129, 0.15)
    }
  }
  
  /// Get border color with opacity (rgba with 0.3 opacity)
  Color get borderColor {
    switch (this) {
      case GmcDomain.communication:
        return const Color(0x4D3B82F6); // rgba(59, 130, 246, 0.3)
      case GmcDomain.safety:
        return const Color(0x4DEF4444); // rgba(239, 68, 68, 0.3)
      case GmcDomain.knowledge:
        return const Color(0x4D8B5CF6); // rgba(139, 92, 246, 0.3)
      case GmcDomain.trust:
        return const Color(0x4D10B981); // rgba(16, 185, 129, 0.3)
    }
  }
}

