import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/profile_stats_service.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/app_bar_with_profile.dart';
import '../../core/design_system.dart';
import '../auth/auth_provider.dart';
import 'achievements.dart';

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(profileStatsProvider);
    final achievements = ref.watch(achievementsProvider);
    
    // Responsive layout constraints
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 600;
    final maxWidth = isWeb ? 1200.0 : double.infinity;
    final horizontalPadding = isWeb ? MetanoiaDesignSystem.spacingXL : MetanoiaDesignSystem.spacingMD;

    return GradientScaffold(
      appBar: AppBarWithProfile(
        title: 'Achievements',
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textOnLight,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: MetanoiaDesignSystem.spacingMD,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Level Progress Card
                statsAsync.when(
                  data: (stats) => _buildLevelProgressCard(stats, isWeb: isWeb),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                
                SizedBox(height: MetanoiaDesignSystem.spacingLG),
                
                // Achievements Section
                if (achievements.isNotEmpty) ...[
                  _buildAchievementsSection(context, achievements, isWeb: isWeb),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildLevelProgressCard(ProfileStats stats, {bool isWeb = false}) {
    final level = LevelSystem.calculateLevel(stats.totalReflections);
    final totalXP = LevelSystem.calculateXP(stats.totalReflections);
    final xpForCurrentLevel = LevelSystem.calculateXPForLevel(level);
    final xpForNextLevel = LevelSystem.calculateXPForNextLevel(level);
    final xpInLevel = totalXP - xpForCurrentLevel;
    final xpNeeded = xpForNextLevel - totalXP;
    final xpNeededForNext = xpForNextLevel - xpForCurrentLevel;
    final levelTitle = LevelSystem.getLevelTitle(level);
    final progress = xpNeededForNext > 0 ? (xpInLevel / xpNeededForNext).clamp(0.0, 1.0) : 1.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(isWeb ? MetanoiaDesignSystem.spacingMD : MetanoiaDesignSystem.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level and Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level',
                      style: MetanoiaDesignSystem.headlineSmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary,
                        fontWeight: MetanoiaDesignSystem.bold,
                      ),
                    ),
                    SizedBox(height: MetanoiaDesignSystem.spacingXS),
                    Text(
                      levelTitle,
                      style: MetanoiaDesignSystem.bodySmall.copyWith(
                        color: MetanoiaDesignSystem.textPrimary.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              // XP Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$xpInLevel / $xpNeededForNext XP',
                    style: MetanoiaDesignSystem.titleMedium.copyWith(
                      color: MetanoiaDesignSystem.textPrimary.withOpacity(0.9),
                      fontWeight: MetanoiaDesignSystem.medium,
                    ),
                  ),
                  SizedBox(height: MetanoiaDesignSystem.spacingXS),
                  Text(
                    '$xpNeeded XP to next level',
                    style: MetanoiaDesignSystem.bodySmall.copyWith(
                      color: MetanoiaDesignSystem.textPrimary.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          // Progress Bar with gradient
          ClipRRect(
            borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
              ),
              child: Stack(
                children: [
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.amber.shade400,
                            Colors.yellow.shade400,
                            Colors.amber.shade500,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: MetanoiaDesignSystem.spacingMD),
          // XP per reflection
          Row(
            children: [
              Icon(
                Icons.star,
                color: Colors.amber.shade400,
                size: 16,
              ),
              SizedBox(width: MetanoiaDesignSystem.spacingXS),
              Text(
                '+100 XP per reflection',
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(BuildContext context, List<Achievement> achievements, {bool isWeb = false}) {
    // Show all achievements in a responsive grid
    final displayAchievements = achievements;
    final unlockedCount = displayAchievements.where((a) => a.isUnlocked).length;
    
    // Responsive grid: 3-4 columns on web/tablet, 2 on mobile
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = isWeb ? (screenWidth > 1000 ? 4 : 3) : 2;
    final spacing = isWeb ? 12.0 : 10.0;
    final childAspectRatio = isWeb ? 1.1 : 1.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Achievements Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Achievements',
              style: MetanoiaDesignSystem.headlineSmall.copyWith(
                color: MetanoiaDesignSystem.textPrimary,
                fontWeight: MetanoiaDesignSystem.bold,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: MetanoiaDesignSystem.spacingMD,
                vertical: MetanoiaDesignSystem.spacingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$unlockedCount / ${displayAchievements.length}',
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: MetanoiaDesignSystem.textPrimary.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: MetanoiaDesignSystem.spacingMD),
        // Responsive Grid (scrollable via parent SingleChildScrollView)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: displayAchievements.length,
          itemBuilder: (context, index) {
            final achievement = displayAchievements[index];
            return _buildAchievementCard(achievement, isWeb: isWeb);
          },
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Achievement achievement, {bool isWeb = false}) {
    final isUnlocked = achievement.isUnlocked;
    final gradient = _getAchievementGradient(achievement.id);
    final glowColor = _getAchievementGlowColor(achievement.id);
    
    // Responsive sizing - reduced further
    final iconSize = isWeb ? 24.0 : 32.0;
    final padding = isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM;
    final starSize = isWeb ? 18.0 : 20.0;
    final starIconSize = isWeb ? 12.0 : 14.0;
    
    return Container(
      decoration: BoxDecoration(
        gradient: isUnlocked ? gradient : null,
        color: isUnlocked ? null : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(isWeb ? 12 : 16),
        border: Border.all(
          color: isUnlocked
              ? Colors.white.withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
          width: isUnlocked ? (isWeb ? 1.5 : 2) : 1,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: glowColor.withOpacity(0.5),
                  blurRadius: isWeb ? 15 : 20,
                  spreadRadius: isWeb ? 1 : 2,
                ),
              ]
            : null,
      ),
      child: Opacity(
        opacity: isUnlocked ? 1.0 : 0.5,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Star icon in top right for unlocked
              if (isUnlocked)
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    width: starSize,
                    height: starSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.star,
                      color: Colors.amber.shade500,
                      size: starIconSize,
                    ),
                  ),
                )
              else
                SizedBox(height: starSize),
              
              // Icon
              Text(
                achievement.icon,
                style: TextStyle(fontSize: iconSize),
              ),
              SizedBox(height: isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM),
              
              // Title
              Text(
                achievement.title,
                textAlign: TextAlign.center,
                style: MetanoiaDesignSystem.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: MetanoiaDesignSystem.semiBold,
                ),
              ),
              SizedBox(height: 4),
              
              // Description
              Text(
                achievement.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: MetanoiaDesignSystem.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              SizedBox(height: isWeb ? MetanoiaDesignSystem.spacingXS : MetanoiaDesignSystem.spacingSM),
              
              // Status or Progress
              if (isUnlocked)
                Text(
                  '✓ Unlocked',
                  style: MetanoiaDesignSystem.labelSmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: MetanoiaDesignSystem.medium,
                  ),
                )
              else if (achievement.progress != null && achievement.currentProgress != null && achievement.targetProgress != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                      child: Container(
                        height: isWeb ? 3 : 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: achievement.progress!.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusSM),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '${achievement.currentProgress} / ${achievement.targetProgress}',
                      textAlign: TextAlign.center,
                      style: MetanoiaDesignSystem.labelSmall.copyWith(
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getAchievementGradient(String achievementId) {
    switch (achievementId) {
      // Milestone Achievements
      case 'first_steps':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3B82F6), // blue-500
            const Color(0xFF2563EB), // blue-600
          ],
        );
      case 'getting_started':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981), // emerald-500
            const Color(0xFF059669), // emerald-600
          ],
        );
      case 'dedicated_learner':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFACC15), // yellow-400
            const Color(0xFFEAB308), // yellow-500
          ],
        );
      case 'reflection_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'clinical_scholar':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      case 'reflection_expert':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEC4899), // pink-500
            const Color(0xFFDB2777), // pink-600
          ],
        );
      case 'reflection_legend':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B), // amber-500
            const Color(0xFFD97706), // amber-600
          ],
        );
      case 'reflection_champion':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFDC2626), // red-600
            const Color(0xFFB91C1C), // red-700
          ],
        );
      // Streak Achievements
      case 'three_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF97316), // orange-500
            const Color(0xFFEA580C), // orange-600
          ],
        );
      case 'weekly_warrior':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF97316), // orange-500
            const Color(0xFFEF4444), // red-500
          ],
        );
      case 'two_week_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEF4444), // red-500
            const Color(0xFFDC2626), // red-600
          ],
        );
      case 'master_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFBBF24), // amber-400
            const Color(0xFFF59E0B), // amber-500
          ],
        );
      case 'sixty_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B), // amber-500
            const Color(0xFFD97706), // amber-600
          ],
        );
      case 'ninety_day_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFDC2626), // red-600
            const Color(0xFFB91C1C), // red-700
          ],
        );
      case 'centurion_streak':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7C2D12), // red-900
            const Color(0xFF991B1B), // red-800
          ],
        );
      // Domain Achievements
      case 'well_rounded':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFA855F7), // purple-500
            const Color(0xFFEC4899), // pink-500
          ],
        );
      case 'domain_explorer':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF06B6D4), // cyan-500
            const Color(0xFF0891B2), // cyan-600
          ],
        );
      case 'domain_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'domain_expert':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      // Monthly Achievements
      case 'monthly_starter':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF14B8A6), // teal-500
            const Color(0xFF0D9488), // teal-600
          ],
        );
      case 'monthly_active':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF06B6D4), // cyan-500
            const Color(0xFF0891B2), // cyan-600
          ],
        );
      case 'monthly_champion':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3B82F6), // blue-500
            const Color(0xFF2563EB), // blue-600
          ],
        );
      // Quality Achievements
      case 'quality_seeker':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFACC15), // yellow-400
            const Color(0xFFEAB308), // yellow-500
          ],
        );
      case 'quality_master':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFBBF24), // amber-400
            const Color(0xFFF59E0B), // amber-500
          ],
        );
      case 'quality_perfectionist':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEC4899), // pink-500
            const Color(0xFFDB2777), // pink-600
          ],
        );
      // Source Type Achievements
      case 'voice_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8B5CF6), // violet-500
            const Color(0xFF7C3AED), // violet-600
          ],
        );
      case 'text_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      case 'versatile_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981), // emerald-500
            const Color(0xFF059669), // emerald-600
          ],
        );
      // Year Configuration Achievements
      case 'multi_year_learner':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF14B8A6), // teal-500
            const Color(0xFF0D9488), // teal-600
          ],
        );
      case 'career_reflector':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6366F1), // indigo-500
            const Color(0xFF4F46E5), // indigo-600
          ],
        );
      default:
        return LinearGradient(
          colors: [Colors.grey.shade600, Colors.grey.shade700],
        );
    }
  }

  Color _getAchievementGlowColor(String achievementId) {
    final gradient = _getAchievementGradient(achievementId);
    return gradient.colors.first;
  }
}
