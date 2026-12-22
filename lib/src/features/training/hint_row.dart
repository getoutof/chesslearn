import 'package:chessground/chessground.dart';
import 'package:flutter/material.dart';

import 'hints.dart';

const _colors = [Color(0xff008657), Color(0xff2869db), Color(0xffcf4b00)];

Set<Arrow> hintArrows(List<Hint> hints) => {
  for (final (i, hint) in hints.indexed)
    Arrow(
      color: _colors[i],
      orig: hint.move.from,
      dest: hint.move.to,
      scale: 0.85,
    ),
};

class HintRow extends StatelessWidget {
  const HintRow(this.hint, this.i, {super.key});
  final Hint hint;
  final int i;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: _colors[i],
          foregroundColor: Colors.white,
          child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 8),
        Text(
          hint.san.first,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(hint.san.skip(1).join(' '))),
        Text(hint.score),
      ],
    ),
  );
}
