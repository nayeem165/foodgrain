import 'package:flutter/material.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/scan_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/scan_tile.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scansAsync = ref.watch(scansProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      body: scansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (scans) {
          if (scans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: AppColors.earthTan),
                  const SizedBox(height: 16),
                  Text(l10n.noHistory),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(scansProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: scans.length,
              itemBuilder: (_, i) => ScanTile(scan: scans[i]),
            ),
          );
        },
      ),
    );
  }
}
