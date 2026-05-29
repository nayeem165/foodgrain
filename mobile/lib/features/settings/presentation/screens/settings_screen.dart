import 'package:flutter/material.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _languages = [
    ('en', 'English'),
    ('hi', 'Hindi'),
    ('kn', 'Kannada'),
    ('ur', 'Urdu'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final offline = ref.watch(offlineModeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          const _SectionHeader('Appearance'),
          SwitchListTile(
            title: Text(l10n.darkMode),
            subtitle: Text(_themeLabel(themeMode)),
            value: themeMode == ThemeMode.dark,
            activeColor: AppColors.primaryGreen,
            onChanged: (dark) {
              ref.read(themeModeProvider.notifier).setTheme(
                    dark ? ThemeMode.dark : ThemeMode.light,
                  );
            },
          ),
          const _SectionHeader(l10n.language),
          ..._languages.map(
            (lang) => RadioListTile<String>(
              title: Text(lang.$2),
              value: lang.$1,
              groupValue: locale.languageCode,
              activeColor: AppColors.primaryGreen,
              onChanged: (code) {
                if (code != null) {
                  ref.read(localeProvider.notifier).setLocale(code);
                }
              },
            ),
          ),
          const _SectionHeader('AI & Data'),
          SwitchListTile(
            title: Text(l10n.offlineMode),
            subtitle: const Text('Use on-device TFLite model only'),
            value: offline,
            activeColor: AppColors.primaryGreen,
            onChanged: (v) async {
              ref.read(offlineModeProvider.notifier).state = v;
              await LocalStorageService.setSetting(
                AppConstants.offlineModeKey,
                v,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.model_training),
            title: const Text('ML Model'),
            subtitle: Text(AppConstants.tfliteModelPath),
          ),
          const _SectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('GrainVision AI'),
            subtitle: Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'Dark theme enabled';
      case ThemeMode.light:
        return 'Light theme enabled';
      default:
        return 'Follow system';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.primaryGreen,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
