import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database.dart';
import 'settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final prefs = state.value;
    final controller = ref.read(settingsProvider.notifier);
    final style = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            if (state.error == SettingsError.read)
              TextButton(
                onPressed: controller.restore,
                child: const Text('Не удалось загрузить. Повторить'),
              ),
            if (state.error == SettingsError.write)
              TextButton(
                onPressed: () => controller.save(prefs),
                child: const Text('Не удалось сохранить. Повторить'),
              ),
            Text('Тема', style: style),
            Wrap(
              spacing: 8,
              children: [
                for (final mode in ThemeMode.values)
                  ChoiceChip(
                    padding: EdgeInsets.zero,
                    label: Text(switch (mode) {
                      ThemeMode.system => 'Системная',
                      ThemeMode.light => 'Светлая',
                      ThemeMode.dark => 'Тёмная',
                    }),
                    selected: prefs.theme == mode,
                    onSelected: (_) =>
                        controller.save(prefs.copyWith(theme: mode)),
                  ),
              ],
            ),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Поворачивать доску после хода'),
              subtitle: const Text('Игра вдвоём'),
              value: prefs.rotate,
              onChanged: (_) => controller.toggleRotation(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Показывать подсказки сразу'),
              subtitle: const Text('Обучение'),
              value: prefs.hints,
              onChanged: controller.setHints,
            ),
            const Divider(height: 28),
            Text('Игра с компьютером', style: style),
            const Text('Выбор по умолчанию для новой игры'),
            const SizedBox(height: 12),
            ComputerOptions(value: prefs, changed: controller.save),
          ],
        ),
      ),
    );
  }
}

class ComputerOptions extends StatelessWidget {
  const ComputerOptions({
    super.key,
    required this.value,
    required this.changed,
  });
  final Preferences value;
  final ValueChanged<Preferences> changed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Ваш цвет', style: Theme.of(context).textTheme.titleMedium),
      Wrap(
        spacing: 8,
        children: [
          for (final color in PlayerColor.values)
            ChoiceChip(
              padding: EdgeInsets.zero,
              label: Text(switch (color) {
                PlayerColor.white => 'Белые',
                PlayerColor.black => 'Чёрные',
                PlayerColor.random => 'Случайно',
              }),
              selected: value.color == color,
              onSelected: (_) => changed(value.copyWith(color: color)),
            ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Для новичков'),
        value: value.beginner,
        onChanged: (v) => changed(value.copyWith(beginner: v)),
      ),
      if (value.beginner)
        const Text('Компьютер просчитывает меньше ходов и иногда ошибается.')
      else ...[
        Text(
          'Уровень сложности: ${value.skill}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Slider(
          value: value.skill.toDouble(),
          max: 20,
          divisions: 20,
          onChanged: (v) => changed(value.copyWith(skill: v.round())),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text('0 · Легче'), Text('20 · Сложнее')],
        ),
      ],
    ],
  );
}
