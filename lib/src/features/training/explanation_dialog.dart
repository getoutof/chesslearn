import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'explanations.dart';

class ExplanationDialog extends StatefulWidget {
  const ExplanationDialog(this.service, this.input, {super.key});
  final Explanations service;
  final Explanation input;
  @override
  State<ExplanationDialog> createState() => _ExplanationDialogState();
}

class _ExplanationDialogState extends State<ExplanationDialog> {
  bool loading = false;
  bool failed = false;

  Future<void> _request(bool replace) async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final service = widget.service;
      if (replace || !await (await service.model()).exists()) {
        final selected = await openFile();
        if (!mounted || selected == null) return;
        await service.install(File(selected.path));
      }
      if (mounted) await service.generate(widget.input);
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    if (loading) widget.service.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.service.cached(widget.input);
    return AlertDialog(
      title: Text(
        text == null ? 'Почему этот ход?' : 'Пояснение локальной модели',
      ),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text ?? widget.input.offline),
          const SizedBox(height: 16),
          if (loading)
            const LinearProgressIndicator()
          else if (failed)
            const Text(
              'Модель не смогла дать проверенный ответ. Выберите другой файл GGUF.',
            )
          else if (text == null)
            const Text(
              'Для пояснения ИИ выберите при первом запуске файл GGUF из доверенного источника. Всё работает на телефоне.',
            ),
        ],
      ),
      actions: [
        if (!loading && text == null)
          TextButton(
            onPressed: () => _request(false),
            child: const Text('Запустить ИИ'),
          ),
        if (!loading)
          TextButton(
            onPressed: () => _request(true),
            child: const Text('Выбрать GGUF'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Закрыть'),
        ),
      ],
    );
  }
}
