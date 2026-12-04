// صفحه‌ی بازی
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/spin_math.dart';
import '../models/game_record.dart';
import '../models/player.dart';
import '../providers/history_provider.dart';
import '../services/feedback_service.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import '../widgets/spin_wheel.dart';
import 'result_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  final List<Player> players;
  final GameMode mode;
  final String? title;
  final int? amount;

  const GameScreen({
    super.key,
    required this.players,
    required this.mode,
    this.title,
    this.amount,
  });

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _spinDuration = Duration(milliseconds: 4800);

  late final AnimationController _controller;
  late Animation<double> _animation;

  double _rotation = 0;
  bool _spinning = false;
  int? _lastTickIndex;
  int? _pickedIndex;
  final Set<int> _saved = <int>{};
  int _round = 1;

  final math.Random _random = math.Random.secure();

  @override
  void initState() {
    super.initState();
    _animation = const AlwaysStoppedAnimation<double>(0);
    _controller = AnimationController(vsync: this, duration: _spinDuration)
      ..addListener(_onAnimationTick)
      ..addStatusListener(_onAnimationStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    final double value = _animation.value;
    final int index = indexAtPointer(value, widget.players.length);
    if (index != _lastTickIndex) {
      _lastTickIndex = index;
      ref.read(feedbackProvider).tick();
    }
    setState(() => _rotation = value);
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _rotation = normalizeAngle(_rotation);
      setState(() => _spinning = false);
      _resolveResult();
    }
  }

  List<int> get _candidates => <int>[
        for (var i = 0; i < widget.players.length; i++)
          if (!_saved.contains(i)) i,
      ];

  void _spin() {
    if (_spinning) return;

    final List<int> candidates = _candidates;
    if (candidates.length < 2) return;

    final int picked = pickIndex(_random, candidates);
    final double target = resolveTargetRotation(
      currentRotation: _rotation,
      index: picked,
      sectorCount: widget.players.length,
    );

    _pickedIndex = picked;
    _lastTickIndex = indexAtPointer(_rotation, widget.players.length);

    _animation = Tween<double>(begin: _rotation, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    ref.read(feedbackProvider).spinStart();
    setState(() => _spinning = true);
    _controller.forward(from: 0);
  }

  Future<void> _resolveResult() async {
    final int? picked = _pickedIndex;
    if (picked == null) return;

    final FeedbackService feedback = ref.read(feedbackProvider);
    await feedback.stop();

    // حالت چرخ: همین نفر بازنده است
    if (widget.mode == GameMode.wheel) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      await feedback.win();
      await _finish(picked);
      return;
    }

    // حالت حذفی: نفر انتخاب‌شده نجات پیدا می‌کند
    setState(() => _saved.add(picked));
    final List<int> remaining = _candidates;

    if (remaining.length <= 1) {
      await feedback.win();
      await _finish(remaining.isEmpty ? picked : remaining.first);
      return;
    }

    await feedback.safe();
    if (!mounted) return;
    setState(() => _round++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.players[picked].name} ${AppStrings.rescuedMessage}',
        ),
        duration: const Duration(milliseconds: 1600),
      ),
    );
  }

  Future<void> _finish(int loserIndex) async {
    final GameRecord record = GameRecord(
      id: Player.newId(),
      date: DateTime.now(),
      players: widget.players.map((Player p) => p.name).toList(),
      loser: widget.players[loserIndex].name,
      mode: widget.mode,
      title: widget.title,
      amount: widget.amount,
    );

    await ref.read(historyProvider.notifier).add(record);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(record: record),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double wheelSize =
        math.min(MediaQuery.sizeOf(context).width - 60, 360.0);
    final bool isElimination = widget.mode == GameMode.elimination;
    final int remaining = _candidates.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          potLabelOf(widget.title) ?? widget.mode.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // نوار وضعیت بازی
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: <Widget>[
                  _InfoPill(
                    icon: Icons.people_alt_rounded,
                    text: AppStrings.playerCount(remaining),
                  ),
                  if (isElimination) ...<Widget>[
                    const SizedBox(width: 8),
                    _InfoPill(
                      icon: Icons.repeat_rounded,
                      text: '${AppStrings.round} ${formatNumber(_round)}',
                    ),
                  ],
                  const Spacer(),
                  if (widget.amount != null)
                    _InfoPill(
                      icon: Icons.payments_rounded,
                      text: formatToman(widget.amount!),
                    ),
                ],
              ),
            ),

            Expanded(
              child: Center(
                child: SpinWheel(
                  players: widget.players,
                  rotation: _rotation,
                  savedIndices: _saved,
                  size: wheelSize,
                ),
              ),
            ),

            // لیست نجات‌یافته‌ها در حالت حذفی
            if (isElimination && _saved.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      for (final int index in _saved)
                        Chip(
                          label: Text(
                            widget.players[index].name,
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              fontSize: 12,
                            ),
                          ),
                          avatar: const Icon(Icons.check_circle_rounded, size: 16),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: FilledButton.icon(
                onPressed: _spinning || remaining < 2 ? null : _spin,
                icon: Icon(
                  _spinning ? Icons.hourglass_top_rounded : Icons.sync_rounded,
                ),
                label: Text(
                  _spinning ? AppStrings.spinning : AppStrings.spin,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primary,
                  disabledBackgroundColor:
                      scheme.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
