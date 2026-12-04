// مدل رکورد بازی و حالت‌های بازی
import '../utils/strings.dart';

enum GameMode { wheel, elimination }

extension GameModeInfo on GameMode {
  /// متن فارسی حالت بازی
  String get label =>
      this == GameMode.wheel ? AppStrings.modeWheel : AppStrings.modeElimination;

  /// توضیح کوتاه حالت بازی
  String get hint => this == GameMode.wheel
      ? AppStrings.modeWheelHint
      : AppStrings.modeEliminationHint;

  /// کلید ذخیره‌سازی
  String get key => this == GameMode.wheel ? 'wheel' : 'elimination';
}

GameMode gameModeFromKey(String? key) =>
    key == 'elimination' ? GameMode.elimination : GameMode.wheel;

/// یک بازی ثبت‌شده در تاریخچه
class GameRecord {
  final String id;
  final DateTime date;
  final List<String> players;
  final String loser;
  final GameMode mode;
  final int? amount;

  const GameRecord({
    required this.id,
    required this.date,
    required this.players,
    required this.loser,
    required this.mode,
    this.amount,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date.toIso8601String(),
        'players': players,
        'loser': loser,
        'mode': mode.key,
        'amount': amount,
      };

  factory GameRecord.fromJson(Map<String, dynamic> json) => GameRecord(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        players: (json['players'] as List<dynamic>).cast<String>(),
        loser: json['loser'] as String,
        mode: gameModeFromKey(json['mode'] as String?),
        amount: json['amount'] as int?,
      );
}
