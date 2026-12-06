// سرویس ذخیره‌سازی محلی با Hive
import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/game_record.dart';
import '../models/split_bill.dart';

class StorageService {
  final Box<dynamic> _settingsBox;
  final Box<dynamic> _playersBox;
  final Box<dynamic> _historyBox;
  final Box<dynamic> _billsBox;

  StorageService._(
    this._settingsBox,
    this._playersBox,
    this._historyBox,
    this._billsBox,
  );

  static const String _settingsName = 'dongi_settings';
  static const String _playersName = 'dongi_players';
  static const String _historyName = 'dongi_history';
  static const String _billsName = 'dongi_bills';

  static const String _soundKey = 'sound_enabled';
  static const String _hapticKey = 'haptic_enabled';
  static const String _themeKey = 'theme_mode';
  static const String _cardStyleKey = 'share_card_style';
  static const String _listKey = 'list';

  /// باز کردن جعبه‌های Hive
  static Future<StorageService> open() async {
    final Box<dynamic> settings = await Hive.openBox<dynamic>(_settingsName);
    final Box<dynamic> players = await Hive.openBox<dynamic>(_playersName);
    final Box<dynamic> history = await Hive.openBox<dynamic>(_historyName);
    final Box<dynamic> bills = await Hive.openBox<dynamic>(_billsName);
    return StorageService._(settings, players, history, bills);
  }

  // -------------------------------------------------------------------------
  // تنظیمات
  // -------------------------------------------------------------------------

  bool get soundEnabled => _settingsBox.get(_soundKey, defaultValue: true) as bool;

  Future<void> setSoundEnabled(bool value) => _settingsBox.put(_soundKey, value);

  bool get hapticEnabled => _settingsBox.get(_hapticKey, defaultValue: true) as bool;

  Future<void> setHapticEnabled(bool value) => _settingsBox.put(_hapticKey, value);

  /// system | light | dark
  String get themeMode => _settingsBox.get(_themeKey, defaultValue: 'system') as String;

  Future<void> setThemeMode(String value) => _settingsBox.put(_themeKey, value);

  /// brand | midnight | sunset
  String get shareCardStyle =>
      _settingsBox.get(_cardStyleKey, defaultValue: 'brand') as String;

  Future<void> setShareCardStyle(String value) =>
      _settingsBox.put(_cardStyleKey, value);

  // -------------------------------------------------------------------------
  // افراد ذخیره‌شده
  // -------------------------------------------------------------------------

  List<String> get savedPlayers {
    final dynamic raw = _playersBox.get(_listKey, defaultValue: const <String>[]);
    return (raw as List<dynamic>).map((dynamic e) => e.toString()).toList();
  }

  Future<void> setSavedPlayers(List<String> names) =>
      _playersBox.put(_listKey, names);

  // -------------------------------------------------------------------------
  // تاریخچه
  // -------------------------------------------------------------------------

  List<GameRecord> get history {
    final dynamic raw = _historyBox.get(_listKey, defaultValue: const <String>[]);
    final List<GameRecord> records = <GameRecord>[];
    for (final dynamic item in raw as List<dynamic>) {
      try {
        records.add(GameRecord.fromJson(
          jsonDecode(item.toString()) as Map<String, dynamic>,
        ));
      } catch (_) {
        // رکورد خراب نادیده گرفته می‌شود تا تاریخچه از کار نیفتد
      }
    }
    return records;
  }

  Future<void> setHistory(List<GameRecord> records) => _historyBox.put(
        _listKey,
        records.map((GameRecord r) => jsonEncode(r.toJson())).toList(),
      );

  // -------------------------------------------------------------------------
  // دنگ‌های مشترک
  // -------------------------------------------------------------------------

  List<SplitBill> get bills {
    final dynamic raw = _billsBox.get(_listKey, defaultValue: const <String>[]);
    final List<SplitBill> bills = <SplitBill>[];
    for (final dynamic item in raw as List<dynamic>) {
      try {
        bills.add(SplitBill.fromJson(
          jsonDecode(item.toString()) as Map<String, dynamic>,
        ));
      } catch (_) {
        // رکورد خراب نادیده گرفته می‌شود تا لیست از کار نیفتد
      }
    }
    return bills;
  }

  Future<void> setBills(List<SplitBill> bills) => _billsBox.put(
        _listKey,
        bills.map((SplitBill b) => jsonEncode(b.toJson())).toList(),
      );
}
