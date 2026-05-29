import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/scan_provider.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/quality_badge.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, this.scanId});

  final String? scanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    if (scanId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No scan ID provided')),
      );
    }

    final scanAsync = ref.watch(scanByIdProvider(scanId!));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final scan = scanAsync.valueOrNull;
              if (scan != null) {
                await PdfService().exportScanReport(scan);
              }
            },
            tooltip: l10n.exportPdf,
          ),
        ],
      ),
      body: scanAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (scan) {
          if (scan == null) {
            return const Center(child: Text('Scan not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: File(scan.imagePath).existsSync()
                        ? Image.file(File(scan.imagePath), fit: BoxFit.cover)
                        : ColoredBox(
                            color: AppColors.wheatGold,
                            child: Icon(Icons.grain, size: 80),
                          ),
                  ),
                ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scan.grainName,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            scan.scientificName,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text('Category: ${scan.category}'),
                        ],
                      ),
                    ),
                    QualityBadge(grade: scan.qualityGrade),
                  ],
                ),
                const SizedBox(height: 20),
                _MetricGrid(scan: scan, l10n: l10n),
                const SizedBox(height: 20),
                _Section(
                  title: l10n.diseaseDetection,
                  child: Row(
                    children: [
                      Icon(
                        scan.diseaseDetected
                            ? Icons.warning_amber
                            : Icons.check_circle,
                        color: scan.diseaseDetected
                            ? AppColors.disease
                            : AppColors.healthy,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          scan.diseaseDetected
                              ? scan.diseaseName
                              : 'No disease detected',
                        ),
                      ),
                    ],
                  ),
                ),
                _Section(
                  title: 'Quality Analysis',
                  child: Column(
                    children: [
                      _issueRow('Damaged grains', '${scan.damagedPercent.toStringAsFixed(1)}%'),
                      _issueRow('Discoloration', scan.discoloration ? 'Yes' : 'No'),
                      _issueRow('Moisture issue', scan.moistureIssue ? 'Yes' : 'No'),
                      _issueRow('Pest damage', scan.pestDamage ? 'Yes' : 'No'),
                      _issueRow('Fungus', scan.fungusDetected ? 'Yes' : 'No'),
                    ],
                  ),
                ),
                _Section(
                  title: l10n.recommendations,
                  child: Column(
                    children: scan.recommendations
                        .map((r) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.eco,
                                      size: 18, color: AppColors.primaryGreen),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(r)),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                if (scan.marketPricePerKg != null)
                  _Section(
                    title: l10n.marketPrices,
                    child: Text(
                      '₹${scan.marketPricePerKg!.toStringAsFixed(2)} / kg',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => PdfService().exportScanReport(scan),
                  icon: const Icon(Icons.save_alt),
                  label: Text(l10n.saveReport),
                ),
                if (scan.isOffline)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Analyzed offline',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _issueRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(value, fontWeight: FontWeight.w500)],
        ),
      );
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.scan, required this.l10n});
  final dynamic scan;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        _MetricCard(
          label: l10n.confidence,
          value: '${scan.confidence.toStringAsFixed(1)}%',
          icon: Icons.psychology,
        ),
        _MetricCard(
          label: l10n.grainCount,
          value: '${scan.grainCount}',
          icon: Icons.numbers,
        ),
        _MetricCard(
          label: l10n.moisture,
          value: '${scan.moisturePrediction.toStringAsFixed(1)}%',
          icon: Icons.water_drop,
        ),
        _MetricCard(
          label: 'Quality Score',
          value: scan.qualityScore.toStringAsFixed(0),
          icon: Icons.grade,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryGreen, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(label, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
