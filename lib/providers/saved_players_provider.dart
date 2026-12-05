// لیست افراد ذخیره‌شده
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'storage_provider.dart';

class SavedPlayersNotifier extends StateNotifier<List<String>> {
  SavedPlayersNotifier(this._storage) : super(_storage.savedPlayers);

  /// سقف اسم‌های ذخیره‌شده
  static const int maxSavedPlayers = 10;

  final StorageService _storage;

  /// true یعنی اسم ذخیره شد؛ false یعنی خالی/تکراری بود یا سقف پر است
  Future<bool> add(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    if (state.length >= maxSavedPlayers) return false;
    if (state.any(
      (String item) => item.toLowerCase() == trimmed.toLowerCase(),
    )) {
      return false;
    }
    final List<String> next = <String>[...state, trimmed];
    await _storage.setSavedPlayers(next);
    state = next;
    return true;
  }

  Future<void> remove(String name) async {
    final List<String> next =
        state.where((String item) => item != name).toList();
    await _storage.setSavedPlayers(next);
    state = next;
  }

  Future<void> rename(String oldName, String newName) async {
    if (newName.trim() == oldName) return;
    final String trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final List<String> next = state
        .map((String item) => item == oldName ? trimmed : item)
        .toList();
    // جلوگیری از تکراری شدن بعد از ویرایش
    final List<String> unique = <String>[];
    for (final String item in next) {
      if (!unique.contains(item)) unique.add(item);
    }
    await _storage.setSavedPlayers(unique);
    state = unique;
  }

  Future<void> clear() async {
    await _storage.setSavedPlayers(const <String>[]);
    state = const <String>[];
  }
}

final StateNotifierProvider<SavedPlayersNotifier, List<String>>
    savedPlayersProvider =
    StateNotifierProvider<SavedPlayersNotifier, List<String>>(
  (ref) => SavedPlayersNotifier(ref.read(storageServiceProvider)),
);
