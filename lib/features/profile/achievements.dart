import '../../services/profile_stats_service.dart';

/// Achievement model
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon; // Icon name or emoji
  final AchievementType type;
  final bool isUnlocked;
  final double? progress; // 0.0 to 1.0 for in-progress achievements
  final int? currentProgress; // Current progress value (e.g., 1)
  final int? targetProgress; // Target progress value (e.g., 7)

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
    required this.isUnlocked,
    this.progress,
    this.currentProgress,
    this.targetProgress,
  });
}

/// Achievement types
enum AchievementType {
  milestone,
  quality,
}

/// Level and XP system
class LevelSystem {
  /// Calculate level based on total reflections
  /// Level formula: level = floor(totalReflections / 5) + 1
  static int calculateLevel(int totalReflections) {
    if (totalReflections == 0) return 1;
    return (totalReflections ~/ 5) + 1;
  }

  /// Calculate total XP (100 XP per reflection)
  static int calculateXP(int totalReflections) {
    return totalReflections * 100;
  }

  /// Calculate XP needed for current level
  static int calculateXPForLevel(int level) {
    // Level 1: 0-500 XP, Level 2: 500-1000 XP, Level 3: 1000-1500 XP, etc.
    return (level - 1) * 500;
  }

  /// Calculate XP needed for next level
  static int calculateXPForNextLevel(int level) {
    return level * 500;
  }

  /// Get level title based on level number
  static String getLevelTitle(int level) {
    if (level <= 1) return 'Beginner Reflector';
    if (level <= 2) return 'Developing Reflector';
    if (level <= 3) return 'Clinical Reflector';
    if (level <= 5) return 'Experienced Reflector';
    if (level <= 7) return 'Advanced Reflector';
    if (level <= 10) return 'Master Reflector';
    return 'Expert Reflector';
  }
}

/// Achievement definitions and unlock logic
class AchievementSystem {
  /// Calculate all achievements based on stats
  /// Returns all available achievements
  static List<Achievement> calculateAchievements(ProfileStats stats) {
    final achievements = <Achievement>[];

    // Milestone Achievements - Reflection Count
    achievements.add(_firstSteps(stats));
    achievements.add(_gettingStarted(stats));
    achievements.add(_dedicatedLearner(stats));
    achievements.add(_reflectionMaster(stats));
    achievements.add(_clinicalScholar(stats));
    achievements.add(_reflectionExpert(stats));
    achievements.add(_reflectionLegend(stats));
    achievements.add(_reflectionChampion(stats));

    // Streak Achievements
    achievements.add(_threeDayStreak(stats));
    achievements.add(_weeklyWarrior(stats));
    achievements.add(_twoWeekStreak(stats));
    achievements.add(_masterReflector(stats));
    achievements.add(_sixtyDayStreak(stats));
    achievements.add(_ninetyDayStreak(stats));
    achievements.add(_centurionStreak(stats));

    // Domain Achievements
    achievements.add(_wellRounded(stats));
    achievements.add(_domainExplorer(stats));
    achievements.add(_domainMaster(stats));
    achievements.add(_domainExpert(stats));

    // Monthly Activity Achievements
    achievements.add(_monthlyStarter(stats));
    achievements.add(_monthlyActive(stats));
    achievements.add(_monthlyChampion(stats));

    // Quality Achievements
    achievements.add(_qualitySeeker(stats));
    achievements.add(_qualityMaster(stats));
    achievements.add(_qualityPerfectionist(stats));

    // Source Type Achievements
    achievements.add(_voiceReflector(stats));
    achievements.add(_textReflector(stats));
    achievements.add(_versatileReflector(stats));

    // Year Configuration Achievements
    achievements.add(_multiYearLearner(stats));
    achievements.add(_careerReflector(stats));

    return achievements;
  }

  // First Steps: Complete your first reflection
  static Achievement _firstSteps(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 1;
    return Achievement(
      id: 'first_steps',
      title: 'First Steps',
      description: 'Complete your first reflection',
      icon: '🎯',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
    );
  }

  // Weekly Warrior: Maintain a 7-day reflection streak
  static Achievement _weeklyWarrior(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 7;
    final progress = stats.streakDays < 7 ? stats.streakDays / 7.0 : null;
    return Achievement(
      id: 'weekly_warrior',
      title: 'Weekly Warrior',
      description: 'Maintain a 7-day reflection streak',
      icon: '🔥',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 7,
    );
  }

  // Dedicated Learner: Complete 10 reflections
  static Achievement _dedicatedLearner(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 10;
    final progress = stats.totalReflections < 10 ? stats.totalReflections / 10.0 : null;
    return Achievement(
      id: 'dedicated_learner',
      title: 'Dedicated Learner',
      description: 'Complete 10 reflections',
      icon: '⭐',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 10,
    );
  }

  // Well Rounded: Reflect on all 4 GMC domains
  static Achievement _wellRounded(ProfileStats stats) {
    final domainsReflected = stats.reflectionsByDomain.values.where((count) => count > 0).length;
    final isUnlocked = domainsReflected >= 4;
    final progress = domainsReflected < 4 ? domainsReflected / 4.0 : null;
    return Achievement(
      id: 'well_rounded',
      title: 'Well Rounded',
      description: 'Reflect on all 4 GMC domains',
      icon: '🌟',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: domainsReflected,
      targetProgress: 4,
    );
  }

  // Master Reflector: Maintain a 30-day streak
  static Achievement _masterReflector(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 30;
    final progress = stats.streakDays < 30 ? stats.streakDays / 30.0 : null;
    return Achievement(
      id: 'master_reflector',
      title: 'Master Reflector',
      description: 'Maintain a 30-day streak',
      icon: '🏆',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 30,
    );
  }

  // Clinical Scholar: Complete 50 reflections
  static Achievement _clinicalScholar(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 50;
    final progress = stats.totalReflections < 50 ? stats.totalReflections / 50.0 : null;
    return Achievement(
      id: 'clinical_scholar',
      title: 'Clinical Scholar',
      description: 'Complete 50 reflections',
      icon: '🎓',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 50,
    );
  }

  // Getting Started: Complete 5 reflections
  static Achievement _gettingStarted(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 5;
    final progress = stats.totalReflections < 5 ? stats.totalReflections / 5.0 : null;
    return Achievement(
      id: 'getting_started',
      title: 'Getting Started',
      description: 'Complete 5 reflections',
      icon: '🌱',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 5,
    );
  }

  // Reflection Master: Complete 25 reflections
  static Achievement _reflectionMaster(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 25;
    final progress = stats.totalReflections < 25 ? stats.totalReflections / 25.0 : null;
    return Achievement(
      id: 'reflection_master',
      title: 'Reflection Master',
      description: 'Complete 25 reflections',
      icon: '📚',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 25,
    );
  }

  // Reflection Expert: Complete 100 reflections
  static Achievement _reflectionExpert(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 100;
    final progress = stats.totalReflections < 100 ? stats.totalReflections / 100.0 : null;
    return Achievement(
      id: 'reflection_expert',
      title: 'Reflection Expert',
      description: 'Complete 100 reflections',
      icon: '💎',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 100,
    );
  }

  // Reflection Legend: Complete 200 reflections
  static Achievement _reflectionLegend(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 200;
    final progress = stats.totalReflections < 200 ? stats.totalReflections / 200.0 : null;
    return Achievement(
      id: 'reflection_legend',
      title: 'Reflection Legend',
      description: 'Complete 200 reflections',
      icon: '👑',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 200,
    );
  }

  // Reflection Champion: Complete 500 reflections
  static Achievement _reflectionChampion(ProfileStats stats) {
    final isUnlocked = stats.totalReflections >= 500;
    final progress = stats.totalReflections < 500 ? stats.totalReflections / 500.0 : null;
    return Achievement(
      id: 'reflection_champion',
      title: 'Reflection Champion',
      description: 'Complete 500 reflections',
      icon: '🏅',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.totalReflections,
      targetProgress: 500,
    );
  }

  // Three Day Streak: Maintain a 3-day reflection streak
  static Achievement _threeDayStreak(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 3;
    final progress = stats.streakDays < 3 ? stats.streakDays / 3.0 : null;
    return Achievement(
      id: 'three_day_streak',
      title: 'Three Day Streak',
      description: 'Maintain a 3-day reflection streak',
      icon: '🔥',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 3,
    );
  }

  // Two Week Streak: Maintain a 14-day reflection streak
  static Achievement _twoWeekStreak(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 14;
    final progress = stats.streakDays < 14 ? stats.streakDays / 14.0 : null;
    return Achievement(
      id: 'two_week_streak',
      title: 'Two Week Streak',
      description: 'Maintain a 14-day reflection streak',
      icon: '⚡',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 14,
    );
  }

  // Sixty Day Streak: Maintain a 60-day reflection streak
  static Achievement _sixtyDayStreak(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 60;
    final progress = stats.streakDays < 60 ? stats.streakDays / 60.0 : null;
    return Achievement(
      id: 'sixty_day_streak',
      title: 'Sixty Day Streak',
      description: 'Maintain a 60-day reflection streak',
      icon: '🌋',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 60,
    );
  }

  // Ninety Day Streak: Maintain a 90-day reflection streak
  static Achievement _ninetyDayStreak(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 90;
    final progress = stats.streakDays < 90 ? stats.streakDays / 90.0 : null;
    return Achievement(
      id: 'ninety_day_streak',
      title: 'Ninety Day Streak',
      description: 'Maintain a 90-day reflection streak',
      icon: '🌠',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 90,
    );
  }

  // Centurion Streak: Maintain a 100-day reflection streak
  static Achievement _centurionStreak(ProfileStats stats) {
    final isUnlocked = stats.streakDays >= 100;
    final progress = stats.streakDays < 100 ? stats.streakDays / 100.0 : null;
    return Achievement(
      id: 'centurion_streak',
      title: 'Centurion Streak',
      description: 'Maintain a 100-day reflection streak',
      icon: '💯',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.streakDays,
      targetProgress: 100,
    );
  }

  // Domain Explorer: Reflect on 2 different GMC domains
  static Achievement _domainExplorer(ProfileStats stats) {
    final domainsReflected = stats.reflectionsByDomain.values.where((count) => count > 0).length;
    final isUnlocked = domainsReflected >= 2;
    final progress = domainsReflected < 2 ? domainsReflected / 2.0 : null;
    return Achievement(
      id: 'domain_explorer',
      title: 'Domain Explorer',
      description: 'Reflect on 2 GMC domains',
      icon: '🗺️',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: domainsReflected,
      targetProgress: 2,
    );
  }

  // Domain Master: Reflect on all 6 GMC domains
  static Achievement _domainMaster(ProfileStats stats) {
    final domainsReflected = stats.reflectionsByDomain.values.where((count) => count > 0).length;
    final isUnlocked = domainsReflected >= 6;
    final progress = domainsReflected < 6 ? domainsReflected / 6.0 : null;
    return Achievement(
      id: 'domain_master',
      title: 'Domain Master',
      description: 'Reflect on all 6 GMC domains',
      icon: '🎯',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: domainsReflected,
      targetProgress: 6,
    );
  }

  // Domain Expert: Have 10+ reflections in each of 4 domains
  static Achievement _domainExpert(ProfileStats stats) {
    final domainsWith10Plus = stats.reflectionsByDomain.values.where((count) => count >= 10).length;
    final isUnlocked = domainsWith10Plus >= 4;
    final progress = domainsWith10Plus < 4 ? domainsWith10Plus / 4.0 : null;
    return Achievement(
      id: 'domain_expert',
      title: 'Domain Expert',
      description: '10+ reflections in 4 domains',
      icon: '🧠',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: domainsWith10Plus,
      targetProgress: 4,
    );
  }

  // Monthly Starter: Complete 3 reflections this month
  static Achievement _monthlyStarter(ProfileStats stats) {
    final isUnlocked = stats.reflectionsThisMonth >= 3;
    final progress = stats.reflectionsThisMonth < 3 ? stats.reflectionsThisMonth / 3.0 : null;
    return Achievement(
      id: 'monthly_starter',
      title: 'Monthly Starter',
      description: 'Complete 3 reflections this month',
      icon: '📅',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.reflectionsThisMonth,
      targetProgress: 3,
    );
  }

  // Monthly Active: Complete 10 reflections this month
  static Achievement _monthlyActive(ProfileStats stats) {
    final isUnlocked = stats.reflectionsThisMonth >= 10;
    final progress = stats.reflectionsThisMonth < 10 ? stats.reflectionsThisMonth / 10.0 : null;
    return Achievement(
      id: 'monthly_active',
      title: 'Monthly Active',
      description: 'Complete 10 reflections this month',
      icon: '📊',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.reflectionsThisMonth,
      targetProgress: 10,
    );
  }

  // Monthly Champion: Complete 20 reflections this month
  static Achievement _monthlyChampion(ProfileStats stats) {
    final isUnlocked = stats.reflectionsThisMonth >= 20;
    final progress = stats.reflectionsThisMonth < 20 ? stats.reflectionsThisMonth / 20.0 : null;
    return Achievement(
      id: 'monthly_champion',
      title: 'Monthly Champion',
      description: 'Complete 20 reflections this month',
      icon: '🏆',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.reflectionsThisMonth,
      targetProgress: 20,
    );
  }

  // Quality Seeker: Average quality score of 3.5+
  static Achievement _qualitySeeker(ProfileStats stats) {
    final isUnlocked = stats.averageQualityScore != null && stats.averageQualityScore! >= 3.5;
    final progress = stats.averageQualityScore != null && stats.averageQualityScore! < 3.5
        ? stats.averageQualityScore! / 3.5
        : null;
    return Achievement(
      id: 'quality_seeker',
      title: 'Quality Seeker',
      description: 'Average quality score of 3.5+',
      icon: '✨',
      type: AchievementType.quality,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.averageQualityScore != null ? (stats.averageQualityScore! * 10).round() : 0,
      targetProgress: 35,
    );
  }

  // Quality Master: Average quality score of 4.0+
  static Achievement _qualityMaster(ProfileStats stats) {
    final isUnlocked = stats.averageQualityScore != null && stats.averageQualityScore! >= 4.0;
    final progress = stats.averageQualityScore != null && stats.averageQualityScore! < 4.0
        ? stats.averageQualityScore! / 4.0
        : null;
    return Achievement(
      id: 'quality_master',
      title: 'Quality Master',
      description: 'Average quality score of 4.0+',
      icon: '💫',
      type: AchievementType.quality,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.averageQualityScore != null ? (stats.averageQualityScore! * 10).round() : 0,
      targetProgress: 40,
    );
  }

  // Quality Perfectionist: Average quality score of 4.5+
  static Achievement _qualityPerfectionist(ProfileStats stats) {
    final isUnlocked = stats.averageQualityScore != null && stats.averageQualityScore! >= 4.5;
    final progress = stats.averageQualityScore != null && stats.averageQualityScore! < 4.5
        ? stats.averageQualityScore! / 4.5
        : null;
    return Achievement(
      id: 'quality_perfectionist',
      title: 'Quality Perfectionist',
      description: 'Average quality score of 4.5+',
      icon: '🌟',
      type: AchievementType.quality,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.averageQualityScore != null ? (stats.averageQualityScore! * 10).round() : 0,
      targetProgress: 45,
    );
  }

  // Voice Reflector: Complete 5 voice reflections
  static Achievement _voiceReflector(ProfileStats stats) {
    final voiceCount = stats.reflectionsBySourceType['voice'] ?? 0;
    final isUnlocked = voiceCount >= 5;
    final progress = voiceCount < 5 ? voiceCount / 5.0 : null;
    return Achievement(
      id: 'voice_reflector',
      title: 'Voice Reflector',
      description: 'Complete 5 voice reflections',
      icon: '🎤',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: voiceCount,
      targetProgress: 5,
    );
  }

  // Text Reflector: Complete 5 text reflections
  static Achievement _textReflector(ProfileStats stats) {
    final textCount = stats.reflectionsBySourceType['text'] ?? 0;
    final isUnlocked = textCount >= 5;
    final progress = textCount < 5 ? textCount / 5.0 : null;
    return Achievement(
      id: 'text_reflector',
      title: 'Text Reflector',
      description: 'Complete 5 text reflections',
      icon: '✍️',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: textCount,
      targetProgress: 5,
    );
  }

  // Versatile Reflector: Use both voice and text reflections
  static Achievement _versatileReflector(ProfileStats stats) {
    final voiceCount = stats.reflectionsBySourceType['voice'] ?? 0;
    final textCount = stats.reflectionsBySourceType['text'] ?? 0;
    final isUnlocked = voiceCount >= 1 && textCount >= 1;
    final progress = isUnlocked ? null : ((voiceCount > 0 ? 0.5 : 0.0) + (textCount > 0 ? 0.5 : 0.0));
    return Achievement(
      id: 'versatile_reflector',
      title: 'Versatile Reflector',
      description: 'Use both voice and text',
      icon: '🔄',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: (voiceCount > 0 ? 1 : 0) + (textCount > 0 ? 1 : 0),
      targetProgress: 2,
    );
  }

  // Multi-Year Learner: Configure 2+ years
  static Achievement _multiYearLearner(ProfileStats stats) {
    final isUnlocked = stats.yearsConfigured >= 2;
    final progress = stats.yearsConfigured < 2 ? stats.yearsConfigured / 2.0 : null;
    return Achievement(
      id: 'multi_year_learner',
      title: 'Multi-Year Learner',
      description: 'Configure 2+ years',
      icon: '📆',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.yearsConfigured,
      targetProgress: 2,
    );
  }

  // Career Reflector: Configure 3+ years
  static Achievement _careerReflector(ProfileStats stats) {
    final isUnlocked = stats.yearsConfigured >= 3;
    final progress = stats.yearsConfigured < 3 ? stats.yearsConfigured / 3.0 : null;
    return Achievement(
      id: 'career_reflector',
      title: 'Career Reflector',
      description: 'Configure 3+ years',
      icon: '🎓',
      type: AchievementType.milestone,
      isUnlocked: isUnlocked,
      progress: progress,
      currentProgress: stats.yearsConfigured,
      targetProgress: 3,
    );
  }
}
