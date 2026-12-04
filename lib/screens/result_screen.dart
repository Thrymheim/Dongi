// صفحه‌ی نتیجه
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_record.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/strings.dart';
import 'game_screen.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final GameRecord record;

  const ResultScreen({super.key, required this.record});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    final math.Random random = math.Random();
    _particles = List<_ConfettiParticle>.generate(
      48,
      (int index) => _ConfettiParticle(
        x: random.nextDouble(),
        start: random.nextDouble(),
        speed: 0.6 + random.nextDouble() * 0.8,
        color: AppColors.wheel[index % AppColors.wheel.length],
        size: 5 + random.nextDouble() * 7,
        spin: (random.nextDouble() - 0.5) * 6,
      ),
    );
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _playAgain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          players: widget.record.players
              .map((String name) => Player(id: Player.newId(), name: name))
              .toList(),
          mode: widget.record.mode,
          title: widget.record.title,
          amount: widget.record.amount,
        ),
      ),
    );
  }

  void _goHome() {
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  Future<void> _share() async {
    final JalaliDate date = JalaliDate.fromDateTime(widget.record.date);
    final String text = <String>[
      AppStrings.loserMessage(widget.record.loser),
      if (widget.record.potLabel != null) widget.record.potLabel!,
      '${AppStrings.modeLabel}: ${widget.record.mode.label}',
      '${AppStrings.participants}: ${widget.record.players.join('، ')}',
      if (widget.record.amount != null)
        '${AppStrings.amountLabelShort}: ${formatToman(widget.record.amount!)}',
      date.longFormatted,
    ].join('\n');

    try {
      await Share.share(
        text,
        subject: AppStrings.shareSubject,
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('متن نتیجه کپی شد')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final GameRecord record = widget.record;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // کانفتی
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confettiController,
                builder: (BuildContext context, Widget? child) => CustomPaint(
                  painter: _ConfettiPainter(
                    particles: _particles,
                    progress: _confettiController.value,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withValues(alpha: 0.18),
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      size: 52,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppStrings.resultTitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // اسم بازنده
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: <Color>[
                          AppColors.primary,
                          AppColors.primary.withValues(alpha: 0.7),
                        ],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 26,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Text(
                      record.loser,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppStrings.loserMessage(record.loser),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    <String>[
                      if (record.potLabel != null) record.potLabel!,
                      record.mode.label,
                      '${formatNumber(record.players.length)} نفر',
                      if (record.amount != null) formatToman(record.amount!),
                    ].join(' • '),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const Spacer(flex: 2),
                  FilledButton.icon(
                    onPressed: _playAgain,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text(AppStrings.playAgain),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _goHome,
                          icon: const Icon(Icons.home_rounded, size: 20),
                          label: const Text(AppStrings.home),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _share,
                          icon: const Icon(Icons.ios_share_rounded, size: 19),
                          label: const Text(AppStrings.share),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double start;
  final double speed;
  final Color color;
  final double size;
  final double spin;

  const _ConfettiParticle({
    required this.x,
    required this.start,
    required this.speed,
    required this.color,
    required this.size,
    required this.spin,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final double opacity = (1 - progress).clamp(0.0, 1.0);

    for (final _ConfettiParticle particle in particles) {
      final double fall = (particle.start + progress * particle.speed) % 1.0;
      final double y = -20 + fall * (size.height + 40);
      final double x = particle.x * size.width +
          math.sin(fall * math.pi * 4) * 18;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.spin * progress * math.pi * 2);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 1.6,
        ),
        Paint()..color = particle.color.withValues(alpha: opacity),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
