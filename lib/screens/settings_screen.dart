// صفحه‌ی تنظیمات
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/saved_players_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/strings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String oldName,
  ) async {
    final TextEditingController controller =
        TextEditingController(text: oldName);

    final String? newName = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.editName),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(hintText: AppStrings.nameHint),
          onSubmitted: (String value) =>
              Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    controller.dispose();

    if (newName == null || newName.isEmpty || newName == oldName) return;
    await ref.read(savedPlayersProvider.notifier).rename(oldName, newName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.nameUpdated)),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.appName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(AppStrings.aboutText, style: TextStyle(height: 1.8)),
            const SizedBox(height: 14),
            const Text(
              '${AppStrings.version} ۱.۰.۰',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppSettings settings = ref.watch(settingsProvider);
    final List<String> savedPlayers = ref.watch(savedPlayersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: <Widget>[
            // صدا و لرزش
            Card(
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    value: settings.soundEnabled,
                    onChanged: (bool value) =>
                        ref.read(settingsProvider.notifier).setSoundEnabled(value),
                    title: const Text(AppStrings.sound),
                    subtitle: const Text(AppStrings.soundHint),
                    secondary: const Icon(Icons.volume_up_rounded),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: settings.hapticEnabled,
                    onChanged: (bool value) => ref
                        .read(settingsProvider.notifier)
                        .setHapticEnabled(value),
                    title: const Text(AppStrings.vibration),
                    subtitle: const Text(AppStrings.vibrationHint),
                    secondary: const Icon(Icons.vibration_rounded),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // حالت نمایش
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.brightness_6_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          AppStrings.themeTitle,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        for (final ThemeMode mode in ThemeMode.values) ...<Widget>[
                          if (mode != ThemeMode.values.first)
                            const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeOption(
                              label: _themeLabel(mode),
                              selected: settings.themeMode == mode,
                              onTap: () => ref
                                  .read(settingsProvider.notifier)
                                  .setThemeMode(mode),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // مدیریت افراد ذخیره‌شده
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.people_alt_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          AppStrings.managePlayers,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Text(
                          '${savedPlayers.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (savedPlayers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          AppStrings.managePlayersEmpty,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      )
                    else
                      for (final String name in savedPlayers)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                tooltip: AppStrings.editName,
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                ),
                                onPressed: () => _editName(context, ref, name),
                              ),
                              IconButton(
                                tooltip: AppStrings.delete,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: scheme.error,
                                ),
                                onPressed: () => ref
                                    .read(savedPlayersProvider.notifier)
                                    .remove(name),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // درباره‌ی اپ
            Card(
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded, color: scheme.primary),
                title: const Text(AppStrings.about),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _showAbout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return AppStrings.themeLight;
      case ThemeMode.dark:
        return AppStrings.themeDark;
      case ThemeMode.system:
        return AppStrings.themeSystem;
    }
  }
}

/// گزینه‌ی انتخاب حالت نمایش
class _ThemeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
