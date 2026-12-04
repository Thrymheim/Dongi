// صفحه‌ی تاریخچه و آمار
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_record.dart';
import '../providers/history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/strings.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.clearHistory),
        content: const Text(AppStrings.clearHistoryConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(historyProvider.notifier).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.historyCleared)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<GameRecord> records = ref.watch(historyProvider);
    final HistoryStats stats = ref.watch(historyStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.historyTitle)),
      body: SafeArea(
        child: records.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 72,
                      color: scheme.onSurface.withValues(alpha: 0.25),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppStrings.noHistory,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.noHistoryHint,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: <Widget>[
                  // آمار کلی
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          icon: Icons.sports_esports_rounded,
                          label: AppStrings.totalGames,
                          value: formatNumber(stats.totalGames),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.groups_rounded,
                          label: AppStrings.totalPlayersLabel,
                          value: formatNumber(stats.totalPlayers),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                  const _SectionTitle(title: AppStrings.whoPaidMost),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < stats.ranking.length; i++) ...<Widget>[
                          if (i > 0) const Divider(height: 1),
                          _RankingTile(
                            rank: i + 1,
                            stats: stats.ranking[i],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const _SectionTitle(title: AppStrings.chartTitle),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
                      child: SizedBox(
                        height: 190,
                        child: CustomPaint(
                          size: const Size(double.infinity, 190),
                          painter: _BarChartPainter(
                            data: stats.ranking.take(6).toList(),
                            barColor: AppColors.primary,
                            labelColor: scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),
                  const _SectionTitle(title: AppStrings.historyTitle),
                  const SizedBox(height: 10),
                  for (final GameRecord record in records) ...<Widget>[
                    _RecordCard(record: record),
                    const SizedBox(height: 10),
                  ],

                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => _clearHistory(context, ref),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                    label: Text(
                      AppStrings.clearHistory,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      );
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 22, color: scheme.primary),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int rank;
  final PlayerStats stats;

  const _RankingTile({required this.rank, required this.stats});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        radius: 17,
        backgroundColor: rank <= 3
            ? AppColors.accent.withValues(alpha: 0.2)
            : scheme.surfaceContainerHighest,
        child: Text(
          formatNumber(rank),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        stats.name,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: stats.amount > 0
          ? Text(
              formatToman(stats.amount),
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurface.withValues(alpha: 0.55),
              ),
            )
          : null,
      trailing: Text(
        AppStrings.times(stats.times),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.primary,
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final GameRecord record;

  const _RecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final JalaliDate date = JalaliDate.fromDateTime(record.date);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.calendar_month_rounded,
                  size: 15,
                  color: scheme.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    date.longFormatted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                if (record.potLabel != null) ...<Widget>[
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        record.potLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    record.mode.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Text(
                  AppStrings.loserLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  record.loser,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (record.amount != null)
                  Text(
                    formatToman(record.amount!),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              record.players.join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.7,
                color: scheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<PlayerStats> data;
  final Color barColor;
  final Color labelColor;

  _BarChartPainter({
    required this.data,
    required this.barColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final double bottomAxis = size.height - 26;
    final int maxValue = data
        .map((PlayerStats s) => s.times)
        .reduce((int a, int b) => math.max(a, b)); // بیشترین تعداد پرداخت
    final double slot = size.width / data.length;
    final double barWidth = math.min(slot * 0.45, 34);

    for (var i = 0; i < data.length; i++) {
      final PlayerStats item = data[i];
      final double ratio = maxValue == 0 ? 0 : item.times / maxValue;
      final double barHeight = ratio * (bottomAxis - 26);
      final double centerX = slot * i + slot / 2;

      final RRect bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          bottomAxis - barHeight,
          barWidth,
          barHeight,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(bar, Paint()..color = barColor);

      // مقدار بالای میله
      final TextPainter valuePainter = TextPainter(
        text: TextSpan(
          text: formatNumber(item.times),
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontFamily: 'Vazirmatn',
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout(maxWidth: slot);
      valuePainter.paint(
        canvas,
        Offset(centerX - valuePainter.width / 2, bottomAxis - barHeight - 18),
      );

      // اسم زیر میله
      final TextPainter namePainter = TextPainter(
        text: TextSpan(
          text: item.name,
          style: TextStyle(
            color: labelColor.withValues(alpha: 0.7),
            fontSize: 10.5,
            fontFamily: 'Vazirmatn',
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: slot - 4);
      namePainter.paint(
        canvas,
        Offset(centerX - namePainter.width / 2, bottomAxis + 6),
      );
    }

    // محور افقی
    canvas.drawLine(
      Offset(0, bottomAxis),
      Offset(size.width, bottomAxis),
      Paint()
        ..color = labelColor.withValues(alpha: 0.15)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.data != data;
}
