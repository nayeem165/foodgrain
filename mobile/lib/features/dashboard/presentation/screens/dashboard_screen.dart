import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/scan_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/scan_tile.dart';
import '../../../../shared/widgets/stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scansAsync = ref.watch(scansProvider);

    return Scaffold(
      body: SafeArea(
        child: scansAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (scans) {
            final total = scans.length;
            final premium =
                scans.where((s) => s.qualityGrade == 'Premium').length;
            final diseased = scans.where((s) => s.diseaseDetected).length;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.dashboard,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    l10n.tagline,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings_outlined),
                              onPressed: () => context.push('/settings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.4,
                          children: [
                            StatCard(
                              title: l10n.totalScans,
                              value: '$total',
                              icon: Icons.document_scanner,
                            ),
                            StatCard(
                              title: l10n.premiumGrains,
                              value: '$premium',
                              icon: Icons.star,
                              color: AppColors.accentGold,
                            ),
                            StatCard(
                              title: 'Diseases Found',
                              value: '$diseased',
                              icon: Icons.biotech,
                              color: AppColors.disease,
                            ),
                            StatCard(
                              title: l10n.moisture,
                              value: scans.isNotEmpty
                                  ? '${scans.first.moisturePrediction.toStringAsFixed(1)}%'
                                  : '—',
                              icon: Icons.water_drop,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildChart(scans),
                        const SizedBox(height: 24),
                        Text(
                          l10n.aiRecommendations,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _RecommendationCard(
                          icon: Icons.tips_and_updates,
                          text: scans.isNotEmpty
                              ? scans.first.recommendations.first
                              : 'Scan grains to get personalized AI storage and farming tips.',
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.marketPrices,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MarketPricesRow(scans: scans),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.recentScans,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/history'),
                              child: const Text('See all'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (scans.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.grain, size: 64, color: AppColors.earthTan),
                          const SizedBox(height: 16),
                          Text(l10n.noHistory),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/scanner'),
                            icon: const Icon(Icons.camera_alt),
                            label: Text(l10n.scanGrain),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => ScanTile(scan: scans[i]),
                        childCount: scans.take(5).length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChart(List scans) {
    final counts = <String, int>{};
    for (final s in scans) {
      counts[s.grainName] = (counts[s.grainName] ?? 0) + 1;
    }
    if (counts.isEmpty) {
      return Card(
        child: SizedBox(
          height: 160,
          child: Center(
            child: Text(
              'Scan chart appears after your first scans',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    final entries = counts.entries.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sections: entries.asMap().entries.map((e) {
                final colors = [
                  AppColors.primaryGreen,
                  AppColors.accentGold,
                  AppColors.earthBrown,
                  AppColors.primaryLight,
                ];
                return PieChartSectionData(
                  value: e.value.value.toDouble(),
                  title: e.value.key,
                  color: colors[e.key % colors.length],
                  radius: 50,
                  titleStyle: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    ).animate().fadeIn();
  }
}

class _MarketPricesRow extends StatelessWidget {
  const _MarketPricesRow({required this.scans});
  final List scans;

  static const _defaults = {
    'Rice': 42.5,
    'Wheat': 28.0,
    'Maize': 22.0,
    'Lentils': 95.0,
  };

  @override
  Widget build(BuildContext context) {
    final grains = scans.isNotEmpty
        ? scans.take(3).map((s) => s.grainName as String).toSet().toList()
        : _defaults.keys.take(3).toList();

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: grains.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final name = grains[i];
          final price = scans.isNotEmpty
              ? (scans.firstWhere(
                    (s) => s.grainName == name,
                    orElse: () => scans.first,
                  ).marketPricePerKg ??
                  _defaults[name] ??
                  30.0)
              : _defaults[name] ?? 30.0;
          return Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('₹$price/kg', style: TextStyle(color: AppColors.primaryGreen)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primaryGreen.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryGreen),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
