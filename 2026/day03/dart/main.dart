import 'dart:io';

typedef Board = List<List<bool>>;

int flatBox(Board board, int x, int y) {
  if (!board[y][x]) {
    return 0;
  }

  var boxes = 0;
  var size = 1;
  while (x + size < board.length && y + size < board.length) {
    if (board[y + size][x] && board[y][x + size] && board[y + size][x + size]) {
      boxes += 1;
    }
    size += 1;
  }
  return boxes;
}

int rotatableBox(Board board, int x, int y) {
  if (!board[y][x]) {
    return 0;
  }

  var boxes = 0;
  var size = 2;
  while (y + size < board.length) {
    for (var rot = 1; rot < size; rot++) {
      if (x - rot >= 0 &&
          x + size - rot < board.length &&
          board[y + size - rot][x - rot] &&
          board[y + rot][x + size - rot] &&
          board[y + size][x + size - 2 * rot]) {
        boxes += 1;
      }
    }
    size += 1;
  }
  return boxes;
}

int part1(Board board) {
  var boxes = 0;
  for (var y = 0; y < board.length; y++) {
    for (var x = 0; x < board[0].length; x++) {
      boxes += flatBox(board, x, y);
    }
  }
  return boxes;
}

int part2(Board board) {
  var boxes = 0;
  for (var y = 0; y < board.length; y++) {
    for (var x = 0; x < board[0].length; x++) {
      boxes += flatBox(board, x, y) + rotatableBox(board, x, y);
    }
  }
  return boxes;
}

void main(List<String> args) {
  final inp = File(args[0]).readAsStringSync();
  final Board board = inp
      .split('\n')
      .where((line) => line.isNotEmpty)
      .map((line) => line.split('').map((c) => c == '#').toList())
      .toList();
  if (!(board.isNotEmpty && board.length == board[0].length)) {
    throw StateError('board must be square');
  }

  print('Part 1: ${part1(board)}');
  print('Part 2: ${part2(board)}');
}
