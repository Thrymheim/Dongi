// تاریخچه‌ی بازی‌ها و آمار
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_record.dart';
import '../services/storage_service.dart';
import 'storage_provider.dart';

class HistoryNotifier extends StateNotifier<List<GameRecord>> {
  HistoryNotifier(this._storage) : super(_storage.history);

  final StorageService _storage;

  Future<void> add(GameRecord record) async {
    final List<GameRecord> next = <GameRecord>[record, ...state];
    await _storage.setHistory(next);
    state = next;
  }

  Future<void> clear() async {
    await _storage.setHistory(const <GameRecord>[]);
    state = const <GameRecord>[];
  }
}

final StateNotifierProvider<HistoryNotifier, List<GameRecord>> historyProvider =
    StateNotifierProvider<HistoryNotifier, List<GameRecord>>(
  (ref) => HistoryNotifier(ref.read(storageServiceProvider)),
);

/// آمار یک نفر
class PlayerStats {
  final String name;
  final int times;
  final int amount;

  const PlayerStats({
    required this.name,
    required this.times,
    required this.amount,
  });
}

/// آمار کلی تاریخچه
class HistoryStats {
  final int totalGames;
  final int totalPlayers;
  final int totalAmount;
  final List<PlayerStats> ranking;

  const HistoryStats({
    required this.totalGames,
    required this.totalPlayers,
    required this.totalAmount,
    required this.ranking,
  });

  factory HistoryStats.from(List<GameRecord> records) {
    final Map<String, int> times = <String, int>{};
    final Map<String, int> amounts = <String, int>{};

    for (final GameRecord record in records) {
      times[record.loser] = (times[record.loser] ?? 0) + 1;
      if (record.amount != null) {
        amounts[record.loser] = (amounts[record.loser] ?? 0) + record.amount!;
      }
    }

    final List<PlayerStats> ranking = times.entries
        .map((MapEntry<String, int> entry) => PlayerStats(
              name: entry.key,
              times: entry.value,
              amount: amounts[entry.key] ?? 0,
            ))
        .toList()
      ..sort((PlayerStats a, PlayerStats b) {
        final int byTimes = b.times.compareTo(a.times);
        return byTimes != 0 ? byTimes : a.name.compareTo(b.name);
      });

    return HistoryStats(
      totalGames: records.length,
      totalPlayers:
          records.fold<int>(0, (int sum, GameRecord r) => sum + r.players.length),
      totalAmount: records.fold<int>(
        0,
        (int sum, GameRecord r) => sum + (r.amount ?? 0),
      ),
      ranking: ranking,
    );
  }
}

final Provider<HistoryStats> historyStatsProvider = Provider<HistoryStats>(
  (ref) => HistoryStats.from(ref.watch(historyProvider)),
);
