import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const bg = Color(0xFF17172E);
const panel = Color(0xFF292947);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tic Tac Toe',
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.grid_3x3,
                size: 90, color: Colors.pinkAccent),
            const SizedBox(height: 20),
            const Text(
              'TIC TAC TOE',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'CHOOSE YOUR GAME MODE',
              style: TextStyle(
                fontSize: 17,
                color: Colors.cyanAccent,
              ),
            ),
            const SizedBox(height: 40),

            modeButton(
              context,
              'PLAYER VS COMPUTER',
              Icons.smart_toy,
              false,
            ),

            const SizedBox(height: 20),

            modeButton(
              context,
              'TWO PLAYERS',
              Icons.people,
              true,
            ),
          ],
        ),
      ),
    );
  }

  Widget modeButton(
    BuildContext context,
    String title,
    IconData icon,
    bool twoPlayers,
  ) {
    return SizedBox(
      width: 270,
      height: 60,
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              twoPlayers ? Colors.cyan.shade800 : Colors.pinkAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GameScreen(twoPlayers: twoPlayers),
            ),
          );
        },
      ),
    );
  }
}

// GAME SCREEN

class GameScreen extends StatefulWidget {
  final bool twoPlayers;

  const GameScreen({super.key, required this.twoPlayers});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {

  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String winner = '';

  int xScore = 0;
  int oScore = 0;
  int draws = 0;

  bool computerThinking = false;
  List<int> winningCells = [];

  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    animation = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // FIND WINNING COMBINATION

  List<int> findWinner() {
    const combinations = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var c in combinations) {
      if (board[c[0]] != '' &&
          board[c[0]] == board[c[1]] &&
          board[c[1]] == board[c[2]]) {
        return c;
      }
    }

    return [];
  }

  // CHECK RESULT

  void checkResult() {
    winningCells = findWinner();

    if (winningCells.isNotEmpty) {
      winner = currentPlayer;

      if (winner == 'X') {
        xScore++;
      } else {
        oScore++;
      }

      controller.forward(from: 0);
    } else if (!board.contains('')) {
      winner = 'Draw';
      draws++;
      controller.forward(from: 0);
    }
  }

  // PLAYER MOVE

  Future<void> playMove(int index) async {
    if (board[index] != '' ||
        winner != '' ||
        computerThinking) return;

    if (!widget.twoPlayers && currentPlayer == 'O') return;

    setState(() {
      board[index] = currentPlayer;
      checkResult();

      if (winner == '' && widget.twoPlayers) {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      } else if (winner == '' && !widget.twoPlayers) {
        currentPlayer = 'O';
        computerThinking = true;
      }
    });

    if (winner != '' || widget.twoPlayers) return;

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      int move = findBestMove();

      if (move != -1) {
        board[move] = 'O';
      }

      currentPlayer = 'O';
      computerThinking = false;

      checkResult();

      if (winner == '') {
        currentPlayer = 'X';
      }
    });
  }

  // COMPUTER AI

  int findBestMove() {
    int bestScore = -1000;
    int bestMove = -1;

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        int score = minimax(false, 0);
        board[i] = '';

        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    return bestMove;
  }

  int minimax(bool maximizing, int depth) {
    List<int> result = findWinner();

    if (result.isNotEmpty) {
      String symbol = board[result[0]];
      if (symbol == 'O') return 10 - depth;
      if (symbol == 'X') return depth - 10;
    }

    if (!board.contains('')) return 0;

    int bestScore = maximizing ? -1000 : 1000;

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = maximizing ? 'O' : 'X';

        int score = minimax(!maximizing, depth + 1);

        board[i] = '';

        if (maximizing) {
          if (score > bestScore) bestScore = score;
        } else {
          if (score < bestScore) bestScore = score;
        }
      }
    }

    return bestScore;
  }

  // RESET BOARD, KEEP SCORES

  void newGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      winner = '';
      winningCells = [];
      computerThinking = false;
    });

    controller.reset();
  }

  // SCORE CARD

  Widget scoreCard(String name, int score, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color),
        ),
        child: Column(
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$score',
              style: TextStyle(
                color: color,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BOARD BOX

  Widget gameBox(int index) {
    bool highlighted = winningCells.contains(index);

    return GestureDetector(
      onTap: () => playMove(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: highlighted
              ? Colors.greenAccent.withOpacity(0.25)
              : panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlighted
                ? Colors.greenAccent
                : Colors.pinkAccent.withOpacity(0.6),
            width: highlighted ? 3 : 1.5,
          ),
          boxShadow: highlighted
              ? [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.4),
                    blurRadius: 15,
                  )
                ]
              : [],
        ),
        child: Center(
          child: AnimatedScale(
            scale: board[index] == '' ? 0.5 : 1,
            duration: const Duration(milliseconds: 250),
            curve: Curves.elasticOut,
            child: Text(
              board[index],
              style: TextStyle(
                fontSize: 55,
                fontWeight: FontWeight.bold,
                color: board[index] == 'X'
                    ? Colors.pinkAccent
                    : Colors.cyanAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // BUILD GAME

  @override
  Widget build(BuildContext context) {
    String status = winner != ''
        ? winner == 'Draw'
            ? "IT'S A DRAW!"
            : widget.twoPlayers
                ? 'PLAYER $winner WINS!'
                : winner == 'X'
                    ? 'YOU WIN!'
                    : 'COMPUTER WINS!'
        : computerThinking
            ? 'COMPUTER IS THINKING...'
            : widget.twoPlayers
                ? "PLAYER $currentPlayer'S TURN"
                : 'YOUR TURN (X)';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: panel,
        title: const Text('TIC TAC TOE'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  widget.twoPlayers
                      ? 'TWO PLAYER MODE'
                      : 'YOU VS COMPUTER',
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    scoreCard(
                      widget.twoPlayers ? 'PLAYER X' : 'YOU (X)',
                      xScore,
                      Colors.pinkAccent,
                    ),
                    scoreCard('DRAWS', draws, Colors.white),
                    scoreCard(
                      widget.twoPlayers ? 'PLAYER O' : 'COMPUTER (O)',
                      oScore,
                      Colors.cyanAccent,
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                ScaleTransition(
                  scale: winner != ''
                      ? animation
                      : const AlwaysStoppedAnimation(1.0),
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: winner == 'X'
                          ? Colors.greenAccent
                          : winner == 'O'
                              ? Colors.cyanAccent
                              : Colors.pinkAccent,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: 330,
                  height: 330,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      return gameBox(index);
                    },
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: newGame,
                  icon: const Icon(Icons.refresh),
                  label: const Text('NEW GAME'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 35,
                      vertical: 16,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'BACK TO MODES',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}