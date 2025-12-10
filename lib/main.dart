import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SnakeGame());
}

class SnakeGame extends StatelessWidget {
  const SnakeGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const int rows = 20;
  static const int columns = 20;
  static const int totalCells = rows * columns;

  List<int> snake = [45, 65, 85];
  int food = 100;
  String direction = "down";
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (isGameOver) {
        timer.cancel();
      } else {
        updateSnake();
      }
    });
  }

  void updateSnake() {
    setState(() {
      int head = snake.last;

      switch (direction) {
        case "up":
          head = head - columns;
          break;
        case "down":
          head = head + columns;
          break;
        case "left":
          head = head - 1;
          break;
        case "right":
          head = head + 1;
          break;
      }

      // Wall collision
      if (head < 0 || head >= totalCells) {
        gameOver();
        return;
      }

      // Left/right wall collision
      if (direction == "left" && head % columns == columns - 1 ||
          direction == "right" && head % columns == 0) {
        gameOver();
        return;
      }

      // Self collision
      if (snake.contains(head)) {
        gameOver();
        return;
      }

      snake.add(head);

      // Eating food
      if (head == food) {
        generateFood();
      } else {
        snake.removeAt(0);
      }
    });
  }

  void generateFood() {
    food = Random().nextInt(totalCells);
  }

  void gameOver() {
    setState(() {
      isGameOver = true;
    });
  }

  void restartGame() {
    setState(() {
      snake = [45, 65, 85];
      direction = "down";
      food = Random().nextInt(totalCells);
      isGameOver = false;
    });
    startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
              ),
              itemBuilder: (context, index) {
                if (snake.contains(index)) {
                  return Container(color: Colors.green);
                } else if (index == food) {
                  return Container(color: Colors.red);
                } else {
                  return Container(
                    margin: const EdgeInsets.all(1),
                    color: Colors.grey[900],
                  );
                }
              },
            ),
          ),
          if (isGameOver)
            Column(
              children: [
                const Text(
                  "GAME OVER",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                  ),
                ),
                ElevatedButton(
                  onPressed: restartGame,
                  child: const Text("Restart"),
                ),
                const SizedBox(height: 20),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(onPressed: () => direction = "up", child: const Text("UP")),
              ElevatedButton(onPressed: () => direction = "left", child: const Text("LEFT")),
              ElevatedButton(onPressed: () => direction = "right", child: const Text("RIGHT")),
              ElevatedButton(onPressed: () => direction = "down", child: const Text("DOWN")),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
