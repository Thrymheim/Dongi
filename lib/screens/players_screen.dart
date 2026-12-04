// صفحه‌ی انتخاب نفرات
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_record.dart';
import '../models/player.dart';
import '../providers/saved_players_provider.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import '../widgets/player_chip.dart';
import 'game_screen.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  static const int _minPlayers = 2;
  static const int _maxPlayers = 8;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _potController = TextEditingController();
  final List<Player> _players = <Player>[];

  GameMode _mode = GameMode.wheel;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _potController.dispose();
    super.dispose();
  }

  void _addPlayer([String? rawName]) {
    final String name = (rawName ?? _nameController.text).trim();

    if (name.isEmpty) {
      setState(() => _error = AppStrings.emptyNameError);
      return;
    }
    if (_players.length >= _maxPlayers) {
      setState(() => _error = AppStrings.maxPlayersError);
      return;
    }
    final bool duplicate = _players.any(
      (Player player) => player.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _error = AppStrings.duplicateNameError);
      return;
    }

    setState(() {
      _players.add(Player(id: Player.newId(), name: name));
      _error = null;
      _nameController.clear();
    });
    FocusScope.of(context).requestFocus(FocusNode());
  }

  void _removePlayer(String id) {
    setState(() {
      _players.removeWhere((Player player) => player.id == id);
      _error = null;
    });
  }

  void _startGame() {
    if (_players.length < _minPlayers) {
      setState(() => _error = AppStrings.minPlayersError);
      return;
    }

    // ذخیره‌ی اسم‌ها برای استفاده‌ی بعدی
    for (final Player player in _players) {
      ref.read(savedPlayersProvider.notifier).add(player.name);
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          players: List<Player>.unmodifiable(_players),
          mode: _mode,
          title: _potController.text.trim().isEmpty
              ? null
              : _potController.text.trim(),
          amount: parseAmount(_amountController.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<String> savedPlayers = ref.watch(savedPlayersProvider);
    final bool canAddMore = _players.length < _maxPlayers;
    final bool canStart = _players.length >= _minPlayers;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.playersTitle)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                children: <Widget>[
                  // ورودی اسم
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          enabled: canAddMore,
                          textInputAction: TextInputAction.done,
                          maxLength: 20,
                          onSubmitted: (_) => _addPlayer(),
                          decoration: const InputDecoration(
                            hintText: AppStrings.nameHint,
                            counterText: '',
                            prefixIcon: Icon(Icons.person_add_alt_1_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 96,
                        height: 56,
                        child: FilledButton(
                          onPressed: canAddMore ? () => _addPlayer() : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(96, 56),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text(AppStrings.add),
                        ),
                      ),
                    ],
                  ),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: 17,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: scheme.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 18),

                  // نفرات فعلی
                  Row(
                    children: <Widget>[
                      Text(
                        AppStrings.playersTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${formatNumber(_players.length)} از ${formatNumber(_maxPlayers)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                      const Spacer(),
                      if (_players.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(_players.clear),
                          child: const Text(AppStrings.clearAll),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_players.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        AppStrings.minPlayersError,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: <Widget>[
                        for (var i = 0; i < _players.length; i++)
                          CurrentPlayerChip(
                            index: i,
                            name: _players[i].name,
                            onDelete: () => _removePlayer(_players[i].id),
                          ),
                      ],
                    ),

                  const SizedBox(height: 22),

                  // افراد ذخیره‌شده
                  Text(
                    AppStrings.savedPlayers,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (savedPlayers.isEmpty)
                    Text(
                      AppStrings.savedPlayersEmpty,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: <Widget>[
                        for (final String name in savedPlayers)
                          SavedPlayerChip(
                            name: name,
                            disabled: _players.any((Player p) =>
                                    p.name.toLowerCase() ==
                                    name.toLowerCase()) ||
                                !canAddMore,
                            onAdd: () => _addPlayer(name),
                          ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // حالت بازی
                  Text(
                    AppStrings.modeLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<GameMode>(
                    segments: const <ButtonSegment<GameMode>>[
                      ButtonSegment<GameMode>(
                        value: GameMode.wheel,
                        label: Text(AppStrings.modeWheel),
                        icon: Icon(Icons.donut_large_rounded),
                      ),
                      ButtonSegment<GameMode>(
                        value: GameMode.elimination,
                        label: Text(AppStrings.modeElimination),
                        icon: Icon(Icons.filter_alt_off_rounded),
                      ),
                    ],
                    selected: <GameMode>{_mode},
                    onSelectionChanged: (Set<GameMode> selection) =>
                        setState(() => _mode = selection.first),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _mode.hint,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.6,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // موضوع حساب (اختیاری)
                  TextField(
                    controller: _potController,
                    maxLength: 24,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: AppStrings.potFieldLabel,
                      hintText: AppStrings.potFieldHint,
                      counterText: '',
                      prefixIcon: Icon(Icons.restaurant_menu_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // مبلغ اختیاری
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹,،٫]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: AppStrings.amountLabel,
                      hintText: AppStrings.amountHint,
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            // دکمه‌ی شروع
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: <Widget>[
                  if (!canStart)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        AppStrings.minPlayersError,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: canStart ? _startGame : null,
                    icon: const Icon(Icons.celebration_rounded),
                    label: const Text(AppStrings.startGame),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
