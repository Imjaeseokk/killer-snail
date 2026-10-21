import 'dart:convert';

import '../models/game_state.dart';
import '../services/storage_service.dart';

class SnailRepository {
  SnailRepository(this.storage);
  final StorageService storage;
  Future<GameState?> load() async {
    final raw = await storage.read();
    if (raw == null) return null;
    // Corrupt/unknown saves propagate an error. Never silently spawn a replacement.
    return GameState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(GameState state) =>
      storage.write(jsonEncode(state.toJson()));
}
