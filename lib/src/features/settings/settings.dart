import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database.dart';

const defaults = Preferences(
  id: 1,
  theme: ThemeMode.system,
  color: PlayerColor.white,
  skill: 5,
  beginner: false,
  rotate: false,
  hints: false,
);

enum SettingsError { read, write }

typedef SettingsState = ({Preferences value, SettingsError? error});
final settingsProvider = NotifierProvider<Settings, SettingsState>(
  Settings.new,
);

class Settings extends Notifier<SettingsState> {
  Future<void> _pending = Future.value();
  Future<void> get saved => _pending;

  @override
  SettingsState build() => (value: defaults, error: null);

  Future<void> restore() async {
    final db = ref.read(databaseProvider);
    try {
      final row = await db.select(db.userPreferences).getSingleOrNull();
      if (ref.mounted) state = (value: row ?? defaults, error: null);
    } catch (error) {
      debugPrint('Ошибка чтения настроек: $error');
      if (ref.mounted) {
        state = (value: defaults, error: SettingsError.read);
      }
    }
  }

  void toggleRotation() =>
      save(state.value.copyWith(rotate: !state.value.rotate));
  void setHints(bool value) => save(state.value.copyWith(hints: value));

  /// Интерфейс обновляем сразу. При быстром движении ползунка пропускаем
  /// снимки, которые устарели до начала записи.
  void save(Preferences value) {
    final db = ref.read(databaseProvider);
    state = (value: value, error: null);
    _pending = _pending.then((_) async {
      if (ref.mounted && !identical(state.value, value)) return;
      try {
        await db.into(db.userPreferences).insertOnConflictUpdate(value);
      } catch (error) {
        debugPrint('Ошибка записи настроек: $error');
        if (ref.mounted && identical(state.value, value)) {
          state = (value: value, error: SettingsError.write);
        }
      }
    });
  }
}
