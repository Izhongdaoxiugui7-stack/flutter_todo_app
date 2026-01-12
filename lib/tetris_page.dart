import 'dart:async';
import 'package:flutter/material.dart';
import 'tetris_game.dart';

class TetrisPage extends StatefulWidget {
  @override
  _TetrisPageState createState() => _TetrisPageState();
}

class _TetrisPageState extends State<TetrisPage> {
  late TetrisBoard board;
  Timer? gameTimer;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    board = TetrisBoard();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void startGame() {
    if (board.gameOver) {
      board.reset();
    }
    setState(() {
      isPlaying = true;
    });
    gameTimer?.cancel();
    gameTimer = Timer.periodic(Duration(milliseconds: 500), (timer) {
      if (!board.gameOver) {
        setState(() {
          board.moveDown();
        });
      } else {
        timer.cancel();
        setState(() {
          isPlaying = false;
        });
        _showGameOverDialog();
      }
    });
  }

  void pauseGame() {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('ゲームオーバー'),
        content: Text('スコア: ${board.score}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                board.reset();
              });
            },
            child: Text('もう一度'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text('終了'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: Text('テトリス'),
        backgroundColor: Colors.purple[700],
        actions: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                'スコア: ${board.score}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ゲームボード
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 2),
                      color: Colors.black,
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: TetrisBoard.cols,
                      ),
                      itemCount: TetrisBoard.rows * TetrisBoard.cols,
                      itemBuilder: (context, index) {
                        int row = index ~/ TetrisBoard.cols;
                        int col = index % TetrisBoard.cols;
                        Color? cellColor = board.grid[row][col];

                        // 現在のピースを描画
                        if (board.currentPiece != null && cellColor == null) {
                          Piece piece = board.currentPiece!;
                          int relRow = row - piece.y;
                          int relCol = col - piece.x;

                          if (relRow >= 0 &&
                              relRow < piece.shape.length &&
                              relCol >= 0 &&
                              relCol < piece.shape[0].length &&
                              piece.shape[relRow][relCol] == 1) {
                            cellColor = tetrominoColors[piece.type];
                          }
                        }

                        return Container(
                          margin: EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: cellColor ?? Colors.grey[800],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 20),
                  // 次のピース表示
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Next',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                          color: Colors.black,
                        ),
                        child: board.nextPiece != null
                            ? Center(
                                child: _buildNextPiecePreview(board.nextPiece!),
                              )
                            : Container(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // コントロールパネル
          Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // 操作ボタン
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 左
                    IconButton(
                      iconSize: 48,
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: isPlaying
                          ? () {
                              setState(() {
                                board.moveLeft();
                              });
                            }
                          : null,
                    ),
                    SizedBox(width: 20),
                    // 回転
                    IconButton(
                      iconSize: 48,
                      icon: Icon(Icons.rotate_right, color: Colors.white),
                      onPressed: isPlaying
                          ? () {
                              setState(() {
                                board.rotate();
                              });
                            }
                          : null,
                    ),
                    SizedBox(width: 20),
                    // 右
                    IconButton(
                      iconSize: 48,
                      icon: Icon(Icons.arrow_forward, color: Colors.white),
                      onPressed: isPlaying
                          ? () {
                              setState(() {
                                board.moveRight();
                              });
                            }
                          : null,
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 下
                    IconButton(
                      iconSize: 48,
                      icon: Icon(Icons.arrow_downward, color: Colors.white),
                      onPressed: isPlaying
                          ? () {
                              setState(() {
                                board.moveDown();
                              });
                            }
                          : null,
                    ),
                    SizedBox(width: 20),
                    // ハードドロップ
                    IconButton(
                      iconSize: 48,
                      icon: Icon(Icons.vertical_align_bottom,
                          color: Colors.white),
                      onPressed: isPlaying
                          ? () {
                              setState(() {
                                board.hardDrop();
                              });
                            }
                          : null,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // スタート/ポーズボタン
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPlaying ? Colors.orange : Colors.green,
                        padding:
                            EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      onPressed: isPlaying ? pauseGame : startGame,
                      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                      label: Text(
                        isPlaying ? 'ポーズ' : 'スタート',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    SizedBox(width: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding:
                            EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                      onPressed: () {
                        pauseGame();
                        setState(() {
                          board.reset();
                        });
                      },
                      icon: Icon(Icons.refresh),
                      label: Text(
                        'リセット',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPiecePreview(Piece piece) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
      ),
      itemCount: 16,
      itemBuilder: (context, index) {
        int row = index ~/ 4;
        int col = index % 4;

        bool isBlock = false;
        if (row < piece.shape.length && col < piece.shape[0].length) {
          isBlock = piece.shape[row][col] == 1;
        }

        return Container(
          margin: EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: isBlock ? tetrominoColors[piece.type] : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}
