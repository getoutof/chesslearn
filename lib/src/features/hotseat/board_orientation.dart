import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings.dart';

final autoRotateProvider = Provider(
  (ref) => ref.watch(settingsProvider.select((s) => s.value.rotate)),
);

/// Доска перевёрнута вручную относительно обычного положения.
final boardFlippedProvider = NotifierProvider<_Toggle, bool>(_Toggle.new);

class _Toggle extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// Чьи фигуры внизу: белые, при автоповороте — сторона, которая ходит;
/// ручной переворот меняет сторону на противоположную.
Side boardOrientation({
  required Side turn,
  required bool autoRotate,
  required bool flipped,
}) {
  final side = autoRotate ? turn : Side.white;
  return flipped ? side.opposite : side;
}
