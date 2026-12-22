import 'package:dartchess/dartchess.dart';

/// Ключ EPD сохраняет очередь хода, права рокировки и взятие на проходе.
/// Счётчики полуходов и ходов зависят от пути к позиции.
String positionKey(Position position) =>
    position.fen.split(' ').take(4).join(' ');
