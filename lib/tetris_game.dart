import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// テトリミノの形状定義
enum Tetromino { I, O, T, S, Z, J, L }

// テトリミノの色
const Map<Tetromino, Color> tetrominoColors = {
  Tetromino.I: Colors.cyan,
  Tetromino.O: Colors.yellow,
  Tetromino.T: Colors.purple,
  Tetromino.S: Colors.green,
  Tetromino.Z: Colors.red,
  Tetromino.J: Colors.blue,
  Tetromino.L: Colors.orange,
};

// テトリミノの形状（回転状態0）
const Map<Tetromino, List<List<int>>> tetrominoShapes = {
  Tetromino.I: [
    [1, 1, 1, 1]
  ],
  Tetromino.O: [
    [1, 1],
    [1, 1]
  ],
  Tetromino.T: [
    [0, 1, 0],
    [1, 1, 1]
  ],
  Tetromino.S: [
    [0, 1, 1],
    [1, 1, 0]
  ],
  Tetromino.Z: [
    [1, 1, 0],
    [0, 1, 1]
  ],
  Tetromino.J: [
    [1, 0, 0],
    [1, 1, 1]
  ],
  Tetromino.L: [
    [0, 0, 1],
    [1, 1, 1]
  ],
};

// ピースクラス
class Piece {
  Tetromino type;
  List<List<int>> shape;
  int x;
  int y;
  int rotation;

  Piece(this.type)
      : shape = List.from(tetrominoShapes[type]!.map((row) => List<int>.from(row))),
        x = 3,
        y = 0,
        rotation = 0;

  // ピースを回転
  void rotate() {
    List<List<int>> newShape = List.generate(
      shape[0].length,
      (i) => List.generate(shape.length, (j) => shape[shape.length - 1 - j][i]),
    );
    shape = newShape;
    rotation = (rotation + 1) % 4;
  }

  // ピースのコピーを作成
  Piece copy() {
    Piece newPiece = Piece(type);
    newPiece.shape = shape.map((row) => List<int>.from(row)).toList();
    newPiece.x = x;
    newPiece.y = y;
    newPiece.rotation = rotation;
    return newPiece;
  }
}

// ゲームボードクラス
class TetrisBoard {
  static const int rows = 20;
  static const int cols = 10;

  List<List<Color?>> grid = List.generate(rows, (_) => List.filled(cols, null));
  Piece? currentPiece;
  Piece? nextPiece;
  int score = 0;
  bool gameOver = false;

  TetrisBoard() {
    _spawnPiece();
  }

  // 新しいピースを生成
  void _spawnPiece() {
    if (nextPiece == null) {
      currentPiece = _randomPiece();
      nextPiece = _randomPiece();
    } else {
      currentPiece = nextPiece;
      nextPiece = _randomPiece();
    }

    // ゲームオーバーチェック
    if (!_canMove(currentPiece!)) {
      gameOver = true;
    }
  }

  Piece _randomPiece() {
    final random = Random();
    final types = Tetromino.values;
    return Piece(types[random.nextInt(types.length)]);
  }

  // ピースが移動可能かチェック
  bool _canMove(Piece piece) {
    for (int i = 0; i < piece.shape.length; i++) {
      for (int j = 0; j < piece.shape[i].length; j++) {
        if (piece.shape[i][j] == 1) {
          int newX = piece.x + j;
          int newY = piece.y + i;

          // 境界チェック
          if (newX < 0 || newX >= cols || newY >= rows) {
            return false;
          }

          // グリッドの衝突チェック
          if (newY >= 0 && grid[newY][newX] != null) {
            return false;
          }
        }
      }
    }
    return true;
  }

  // ピースを左に移動
  bool moveLeft() {
    if (gameOver || currentPiece == null) return false;
    currentPiece!.x--;
    if (!_canMove(currentPiece!)) {
      currentPiece!.x++;
      return false;
    }
    return true;
  }

  // ピースを右に移動
  bool moveRight() {
    if (gameOver || currentPiece == null) return false;
    currentPiece!.x++;
    if (!_canMove(currentPiece!)) {
      currentPiece!.x--;
      return false;
    }
    return true;
  }

  // ピースを回転
  bool rotate() {
    if (gameOver || currentPiece == null) return false;
    Piece temp = currentPiece!.copy();
    currentPiece!.rotate();
    if (!_canMove(currentPiece!)) {
      currentPiece = temp;
      return false;
    }
    return true;
  }

  // ピースを下に移動
  bool moveDown() {
    if (gameOver || currentPiece == null) return false;
    currentPiece!.y++;
    if (!_canMove(currentPiece!)) {
      currentPiece!.y--;
      _lockPiece();
      return false;
    }
    return true;
  }

  // ピースを一番下まで落とす
  void hardDrop() {
    if (gameOver || currentPiece == null) return;
    while (moveDown()) {}
  }

  // ピースをグリッドに固定
  void _lockPiece() {
    if (currentPiece == null) return;

    for (int i = 0; i < currentPiece!.shape.length; i++) {
      for (int j = 0; j < currentPiece!.shape[i].length; j++) {
        if (currentPiece!.shape[i][j] == 1) {
          int x = currentPiece!.x + j;
          int y = currentPiece!.y + i;
          if (y >= 0 && y < rows && x >= 0 && x < cols) {
            grid[y][x] = tetrominoColors[currentPiece!.type];
          }
        }
      }
    }

    _clearLines();
    _spawnPiece();
  }

  // ラインを消去
  void _clearLines() {
    int linesCleared = 0;
    for (int i = rows - 1; i >= 0; i--) {
      if (grid[i].every((cell) => cell != null)) {
        grid.removeAt(i);
        grid.insert(0, List.filled(cols, null));
        linesCleared++;
        i++; // 同じ行を再チェック
      }
    }

    // スコア計算
    if (linesCleared > 0) {
      score += linesCleared * linesCleared * 100;
    }
  }

  // ゲームをリセット
  void reset() {
    grid = List.generate(rows, (_) => List.filled(cols, null));
    currentPiece = null;
    nextPiece = null;
    score = 0;
    gameOver = false;
    _spawnPiece();
  }
}
