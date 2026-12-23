import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'features/settings/settings.dart';
import 'features/home/home_screen.dart';

class ChessLearnApp extends ConsumerWidget {
  const ChessLearnApp({super.key});

  static const title = 'ChessLearn';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: title,
      themeMode: ref.watch(settingsProvider.select((s) => s.value.theme)),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
