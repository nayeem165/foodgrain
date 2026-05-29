import 'package:flutter/material.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/scan_provider.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final demo = ref.watch(demoUserProvider);
    final scansAsync = ref.watch(scansProvider);

    final user = auth.valueOrNull ?? demo;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.2),
              child: Text(
                (user?.displayName ?? 'F')[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.displayName ?? 'Guest',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              user?.email ?? '',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            scansAsync.when(
              data: (scans) => Card(
                child: ListTile(
                  leading: const Icon(Icons.document_scanner),
                  title: const Text('Total Scans'),
                  trailing: Text(
                    '${scans.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),
            _ProfileTile(
              icon: Icons.settings,
              title: l10n.settings,
              onTap: () => context.push('/settings'),
            ),
            _ProfileTile(
              icon: Icons.cloud_sync,
              title: 'Cloud Sync',
              subtitle: 'Sync scans with Firebase',
              onTap: () {},
            ),
            _ProfileTile(
              icon: Icons.logout,
              title: 'Sign Out',
              onTap: () async {
                ref.read(demoUserProvider.notifier).state = null;
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryGreen),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
