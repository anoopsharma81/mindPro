import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../reflections/data/reflection_repository.dart';
import '../../reflections/data/reflection.dart';
import '../../../common/models/gmc_domain.dart';

class CognitiveGraphPage extends ConsumerStatefulWidget {
  const CognitiveGraphPage({super.key});

  @override
  ConsumerState<CognitiveGraphPage> createState() => _CognitiveGraphPageState();
}

class _CognitiveGraphPageState extends ConsumerState<CognitiveGraphPage> {
  List<Reflection> _reflections = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReflections();
  }

  Future<void> _loadReflections() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(reflectionRepositoryProvider);
      final reflections = await repo.list();
      
      setState(() {
        _reflections = reflections;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Map<int, int> _getDomainCounts() {
    final counts = <int, int>{};
    for (final reflection in _reflections) {
      if (reflection.domains != null) {
        for (final domain in reflection.domains!) {
          counts[domain] = (counts[domain] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          'Cognitive Graph',
          style: MetanoiaDesignSystem.titleLarge.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
            fontWeight: MetanoiaDesignSystem.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: MetanoiaDesignSystem.textPrimary,
          ),
          onPressed: () => context.go('/'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: MetanoiaDesignSystem.accentTeal,
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: MetanoiaDesignSystem.semanticError,
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingMD),
                        Text(
                          'Error loading reflections',
                          style: MetanoiaDesignSystem.titleMedium.copyWith(
                            color: MetanoiaDesignSystem.textPrimary,
                          ),
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingSM),
                        Text(
                          _error!,
                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                            color: MetanoiaDesignSystem.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: MetanoiaDesignSystem.spacingLG),
                        ElevatedButton(
                          onPressed: _loadReflections,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MetanoiaDesignSystem.accentTeal,
                          ),
                          child: Text(
                            'Retry',
                            style: MetanoiaDesignSystem.labelLarge.copyWith(
                              color: MetanoiaDesignSystem.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : _reflections.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.psychology_outlined,
                              size: 64,
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingMD),
                            Text(
                              'No reflections yet',
                              style: MetanoiaDesignSystem.titleMedium.copyWith(
                                color: MetanoiaDesignSystem.textPrimary,
                              ),
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingSM),
                            Text(
                              'Create reflections to see your cognitive graph',
                              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                color: MetanoiaDesignSystem.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: MetanoiaDesignSystem.spacingLG),
                            ElevatedButton(
                              onPressed: () => context.go('/reflections/input-method'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: MetanoiaDesignSystem.accentTeal,
                              ),
                              child: Text(
                                'Create Reflection',
                                style: MetanoiaDesignSystem.labelLarge.copyWith(
                                  color: MetanoiaDesignSystem.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Text(
                            'Your Reflection Network',
                            style: MetanoiaDesignSystem.headlineSmall.copyWith(
                              color: MetanoiaDesignSystem.textPrimary,
                              fontWeight: MetanoiaDesignSystem.bold,
                            ),
                          ),
                          SizedBox(height: MetanoiaDesignSystem.spacingSM),
                          Text(
                            'Visualize connections between your reflections and GMC domains',
                            style: MetanoiaDesignSystem.bodyMedium.copyWith(
                              color: MetanoiaDesignSystem.textSecondary,
                            ),
                          ),
                          SizedBox(height: MetanoiaDesignSystem.spacingXXL),

                          // Domain Distribution Card
                          Container(
                            decoration: MetanoiaDesignSystem.translucentCardDecoration,
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.pie_chart,
                                      color: MetanoiaDesignSystem.accentTeal,
                                      size: 24,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      'Domain Distribution',
                                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                                        color: MetanoiaDesignSystem.textPrimary,
                                        fontWeight: MetanoiaDesignSystem.semiBold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                ...GmcDomain.values.map((domain) {
                                  final count = _getDomainCounts()[domain.number] ?? 0;
                                  final percentage = _reflections.isEmpty
                                      ? 0.0
                                      : (count / _reflections.length * 100);
                                  
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: MetanoiaDesignSystem.spacingMD,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 12,
                                                  height: 12,
                                                  decoration: BoxDecoration(
                                                    color: domain.color,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                SizedBox(
                                                    width: MetanoiaDesignSystem.spacingSM),
                                                Text(
                                                  domain.shortName,
                                                  style: MetanoiaDesignSystem.bodyMedium
                                                      .copyWith(
                                                    color: MetanoiaDesignSystem.textPrimary,
                                                    fontWeight: MetanoiaDesignSystem.medium,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              '$count (${percentage.toStringAsFixed(1)}%)',
                                              style: MetanoiaDesignSystem.bodySmall.copyWith(
                                                color: MetanoiaDesignSystem.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: MetanoiaDesignSystem.spacingXS),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              MetanoiaDesignSystem.radiusSM),
                                          child: LinearProgressIndicator(
                                            value: percentage / 100,
                                            minHeight: 8,
                                            backgroundColor: MetanoiaDesignSystem.surfaceDark
                                                .withOpacity(0.2),
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              domain.color,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),

                          SizedBox(height: MetanoiaDesignSystem.spacingLG),

                          // Reflection Network Visualization
                          Container(
                            decoration: MetanoiaDesignSystem.translucentCardDecoration,
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_tree,
                                      color: MetanoiaDesignSystem.accentTeal,
                                      size: 24,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      'Reflection Network',
                                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                                        color: MetanoiaDesignSystem.textPrimary,
                                        fontWeight: MetanoiaDesignSystem.semiBold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                Container(
                                  height: 300,
                                  decoration: BoxDecoration(
                                    color: MetanoiaDesignSystem.surfaceDark.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(
                                        MetanoiaDesignSystem.radiusMD),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.psychology,
                                          size: 64,
                                          color: MetanoiaDesignSystem.textSecondary
                                              .withOpacity(0.5),
                                        ),
                                        SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                        Text(
                                          'Network visualization',
                                          style: MetanoiaDesignSystem.bodyMedium.copyWith(
                                            color: MetanoiaDesignSystem.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: MetanoiaDesignSystem.spacingXS),
                                        Text(
                                          'Coming soon',
                                          style: MetanoiaDesignSystem.bodySmall.copyWith(
                                            color: MetanoiaDesignSystem.textSecondary
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: MetanoiaDesignSystem.spacingLG),

                          // Statistics
                          Container(
                            decoration: MetanoiaDesignSystem.translucentCardDecoration,
                            padding: EdgeInsets.all(MetanoiaDesignSystem.spacingLG),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.analytics,
                                      color: MetanoiaDesignSystem.accentTeal,
                                      size: 24,
                                    ),
                                    SizedBox(width: MetanoiaDesignSystem.spacingSM),
                                    Text(
                                      'Statistics',
                                      style: MetanoiaDesignSystem.titleMedium.copyWith(
                                        color: MetanoiaDesignSystem.textPrimary,
                                        fontWeight: MetanoiaDesignSystem.semiBold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                _buildStatRow(
                                  'Total Reflections',
                                  '${_reflections.length}',
                                  Icons.description,
                                ),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                Divider(color: MetanoiaDesignSystem.borderLight),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                _buildStatRow(
                                  'Domains Covered',
                                  '${_getDomainCounts().length}/4',
                                  Icons.category,
                                ),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                Divider(color: MetanoiaDesignSystem.borderLight),
                                SizedBox(height: MetanoiaDesignSystem.spacingMD),
                                _buildStatRow(
                                  'Most Active Domain',
                                  _getMostActiveDomain(),
                                  Icons.trending_up,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: MetanoiaDesignSystem.textSecondary,
            ),
            SizedBox(width: MetanoiaDesignSystem.spacingSM),
            Text(
              label,
              style: MetanoiaDesignSystem.bodyMedium.copyWith(
                color: MetanoiaDesignSystem.textSecondary,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: MetanoiaDesignSystem.titleSmall.copyWith(
            color: MetanoiaDesignSystem.textPrimary,
            fontWeight: MetanoiaDesignSystem.semiBold,
          ),
        ),
      ],
    );
  }

  String _getMostActiveDomain() {
    final counts = _getDomainCounts();
    if (counts.isEmpty) return 'None';
    
    final maxEntry = counts.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    
    return GmcDomain.fromNumber(maxEntry.key).shortName;
  }
}

