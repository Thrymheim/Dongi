// صفحه‌ی تنظیمات
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/share_card_style.dart';
import '../providers/saved_players_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/format.dart';
import '../utils/strings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _savedNameController = TextEditingController();
  String? _savedError;

  @override
  void dispose() {
    _savedNameController.dispose();
    super.dispose();
  }

  Future<void> _addSavedPlayer(List<String> savedPlayers) async {
    final String name = _savedNameController.text.trim();

    if (name.isEmpty) {
      setState(() => _savedError = AppStrings.emptyNameError);
      return;
    }
    if (savedPlayers.length >= SavedPlayersNotifier.maxSavedPlayers) {
      setState(() => _savedError = AppStrings.savedPlayersFull);
      return;
    }
    final bool duplicate = savedPlayers.any(
      (String item) => item.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _savedError = AppStrings.savedPlayersDuplicate);
      return;
    }

    final bool added =
        await ref.read(savedPlayersProvider.notifier).add(name);
    if (!mounted) return;
    setState(() {
      _savedError = added ? null : AppStrings.savedPlayersFull;
      if (added) _savedNameController.clear();
    });
    if (added) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.savedPlayerAdded)),
      );
    }
  }

  Future<void> _editName(String oldName) async {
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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.nameUpdated)),
    );
  }

  void _showAbout() {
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
              AppStrings.madeBy,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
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
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppSettings settings = ref.watch(settingsProvider);
    final List<String> savedPlayers = ref.watch(savedPlayersProvider);
    final bool savedFull =
        savedPlayers.length >= SavedPlayersNotifier.maxSavedPlayers;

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

            // سبک کارت نتیجه
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.palette_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          AppStrings.cardStyleLabel,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        for (final ShareCardStyle style
                            in ShareCardStyle.values) ...<Widget>[
                          if (style != ShareCardStyle.values.first)
                            const SizedBox(width: 8),
                          Expanded(
                            child: _CardStyleOption(
                              style: style,
                              selected: settings.shareCardStyle == style,
                              onTap: () => ref
                                  .read(settingsProvider.notifier)
                                  .setShareCardStyle(style),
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
                          '${formatNumber(savedPlayers.length)} از '
                          '${formatNumber(SavedPlayersNotifier.maxSavedPlayers)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // افزودن اسم جدید
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _savedNameController,
                            enabled: !savedFull,
                            maxLength: 20,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addSavedPlayer(savedPlayers),
                            onChanged: (_) {
                              if (_savedError != null) {
                                setState(() => _savedError = null);
                              }
                            },
                            decoration: InputDecoration(
                              hintText: savedFull
                                  ? AppStrings.savedPlayersFull
                                  : AppStrings.savedPlayersAddHint,
                              counterText: '',
                              isDense: true,
                              prefixIcon:
                                  const Icon(Icons.person_add_alt_1_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 48,
                          width: 48,
                          child: FilledButton(
                            onPressed: savedFull
                                ? null
                                : () => _addSavedPlayer(savedPlayers),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Icon(Icons.add_rounded),
                          ),
                        ),
                      ],
                    ),
                    if (_savedError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _savedError!,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.error,
                          ),
                        ),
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
                                onPressed: () => _editName(name),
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
                subtitle: const Text(AppStrings.madeBy),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: _showAbout,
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

/// گزینه‌ی انتخاب سبک کارت نتیجه
class _CardStyleOption extends StatelessWidget {
  final ShareCardStyle style;
  final bool selected;
  final VoidCallback onTap;

  const _CardStyleOption({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ShareCardPalette palette = style.palette;

    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: palette.gradient,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                style.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? scheme.primary : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
