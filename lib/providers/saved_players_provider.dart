// لیست افراد ذخیره‌شده
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'storage_provider.dart';

class SavedPlayersNotifier extends StateNotifier<List<String>> {
  SavedPlayersNotifier(this._storage) : super(_storage.savedPlayers);

  final StorageService _storage;

  Future<void> add(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty || state.contains(trimmed)) return;
    final List<String> next = <String>[...state, trimmed];
    await _storage.setSavedPlayers(next);
    state = next;
  }

  Future<void> remove(String name) async {
    final List<String> next =
        state.where((String item) => item != name).toList();
    await _storage.setSavedPlayers(next);
    state = next;
  }

  Future<void> rename(String oldName, String newName) async {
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
