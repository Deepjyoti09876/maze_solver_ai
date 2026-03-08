import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MazeApp());
}

class MazeApp extends StatelessWidget {
  const MazeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GridSelectionScreen(),
    );
  }
}
//GRID SIZE SELECTION SCREEN//
class GridSelectionScreen extends StatefulWidget {
  const GridSelectionScreen({super.key});

  @override
  State<GridSelectionScreen> createState() => _GridSelectionScreenState();
}

class _GridSelectionScreenState extends State<GridSelectionScreen> {
  int selectedSize = 12;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withOpacity(0.4),
                blurRadius: 20,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "CYBER MAZE",
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 30),
              const Text("Select Grid Size",
                  style: TextStyle(color: Colors.cyanAccent)),
              const SizedBox(height: 10),
              DropdownButton<int>(
                dropdownColor: Colors.black,
                value: selectedSize,
                style: const TextStyle(color: Colors.cyanAccent),
                items: [8, 10, 12, 15, 20]
                    .map((size) => DropdownMenuItem(
                  value: size,
                  child: Text("$size x $size"),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedSize = value!;
                  });
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            MazeScreen(gridSize: selectedSize)),
                  );
                },
                child: const Text("START"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

//MAZE SCREEN//

class MazeScreen extends StatefulWidget {
  final int gridSize;
  const MazeScreen({super.key, required this.gridSize});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen>
    with SingleTickerProviderStateMixin {

  late int gridSize;
  late int startRow;
  late int startCol;
  late int endRow;
  late int endCol;

  bool isRunning = false;
  bool isPaused = false;
  bool stopExecution = false;
  bool reachedGoal = false;
  bool noPathFound = false;

  String selectedAlgorithm = "BFS";
  double speed = 60;

  int visitedCount = 0;
  int pathLength = 0;
  int executionTime = 0;

  int currentRow = 0;
  int currentCol = 0;

  late List<List<bool>> walls;
  late List<List<bool>> visited;
  late List<List<bool>> path;

  late AnimationController pulseController;
  late Animation<double> pulseAnimation;

  @override
  void initState() {
    super.initState();
    gridSize = widget.gridSize;
    startRow = 0;
    startCol = 0;
    endRow = gridSize - 1;
    endCol = gridSize - 1;

    _initializeGrid();

    pulseController =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);

    pulseAnimation =
        Tween<double>(begin: 0.9, end: 1.1).animate(pulseController);
  }

  void _initializeGrid() {
    walls =
        List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    visited =
        List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    path =
        List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));

    currentRow = startRow;
    currentCol = startCol;

    visitedCount = 0;
    pathLength = 0;
    executionTime = 0;
    reachedGoal = false;
    noPathFound = false;
  }
//WALL TOGGLE//
  void toggleWall(int row, int col) {
    if (isRunning && !isPaused) return;
    if ((row == startRow && col == startCol) ||
        (row == endRow && col == endCol)) return;

    setState(() {
      walls[row][col] = !walls[row][col];
    });
  }
//RANDOM WALLS//
  void generateRandomWalls() {
    if (isRunning && !isPaused) return;

    Random random = Random();
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if ((i == startRow && j == startCol) ||
            (i == endRow && j == endCol)) continue;
        walls[i][j] = random.nextBool() && random.nextBool();
      }
    }

    setState(() {});
  }
//CLEAR WALLS//
  void clearWalls() {
    if (isRunning && !isPaused) return;

    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        walls[i][j] = false;
      }
    }

    setState(() {});
  }

//DIFFERENT ALGOSS////

  void runSelectedAlgorithm() {
    if (isRunning) return;

    stopExecution = false;
    isPaused = false;

    if (selectedAlgorithm == "BFS") {
      _search(useStack: false, useAStar: false);
    } else if (selectedAlgorithm == "DFS") {
      _search(useStack: true, useAStar: false);
    } else {
      _search(useStack: false, useAStar: true);
    }
  }

  Future<void> _search(
      {required bool useStack, required bool useAStar}) async {

    setState(() {
      isRunning = true;
      visited =
          List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
      path =
          List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
      visitedCount = 0;
      pathLength = 0;
      noPathFound = false;
    });

    Stopwatch stopwatch = Stopwatch()..start();

    Map<String, String?> parent = {};
    Map<String, int> gCost = {};
    Set<String> visitedSet = {};
    List<List<int>> structure = [];

    structure.add([startRow, startCol]);
    visitedSet.add("$startRow-$startCol");
    gCost["$startRow-$startCol"] = 0;

    bool found = false;

    while (structure.isNotEmpty) {

      if (stopExecution) break;

      while (isPaused) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      List<int> current;

      if (useStack) {
        current = structure.removeLast();
      } else if (useAStar) {
        structure.sort((a, b) {
          int f1 = (gCost["${a[0]}-${a[1]}"] ?? 9999) +
              (endRow - a[0]).abs() +
              (endCol - a[1]).abs();
          int f2 = (gCost["${b[0]}-${b[1]}"] ?? 9999) +
              (endRow - b[0]).abs() +
              (endCol - b[1]).abs();
          return f1.compareTo(f2);
        });
        current = structure.removeAt(0);
      } else {
        current = structure.removeAt(0);
      }

      int row = current[0];
      int col = current[1];

      setState(() {
        currentRow = row;
        currentCol = col;
        visited[row][col] = true;
        visitedCount++;
      });

      if (row == endRow && col == endCol) {
        found = true;
        reachedGoal = true;
        break;
      }

      await Future.delayed(Duration(milliseconds: speed.toInt()));

      List<List<int>> directions = [
        [0, 1],
        [1, 0],
        [0, -1],
        [-1, 0]
      ];

      for (var d in directions) {
        int nr = row + d[0];
        int nc = col + d[1];

        if (nr < 0 ||
            nr >= gridSize ||
            nc < 0 ||
            nc >= gridSize ||
            walls[nr][nc] ||
            visitedSet.contains("$nr-$nc")) continue;

        visitedSet.add("$nr-$nc");
        parent["$nr-$nc"] = "$row-$col";
        gCost["$nr-$nc"] = (gCost["$row-$col"] ?? 0) + 1;
        structure.add([nr, nc]);
      }
    }

    stopwatch.stop();
    executionTime = stopwatch.elapsedMilliseconds;

    if (found) {
      await _reconstructPath(parent);
    } else {
      noPathFound = true;
    }

    setState(() {
      isRunning = false;
    });
  }

  Future<void> _reconstructPath(Map<String, String?> parent) async {
    String current = "$endRow-$endCol";

    while (parent.containsKey(current)) {

      if (stopExecution) break;

      while (isPaused) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      var parts = current.split("-");
      int r = int.parse(parts[0]);
      int c = int.parse(parts[1]);

      setState(() {
        path[r][c] = true;
        pathLength++;
      });

      await Future.delayed(Duration(milliseconds: speed.toInt()));
      current = parent[current]!;
    }
  }

//GRIDCELL UI//

  Widget buildCell(int row, int col) {
    return GestureDetector(
      onTap: () => toggleWall(row, col),
      child: Container(
        decoration: BoxDecoration(
          color: getCellColor(row, col),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (row == endRow && col == endCol)
              ScaleTransition(
                scale: pulseAnimation,
                child: Image.asset("assets/smolcheese.png"),
              ),
            if (row == currentRow && col == currentCol)
              AnimatedScale(
                scale: isRunning ? 1.2 : 1,
                duration: const Duration(milliseconds: 200),
                child: Image.asset("assets/smoljerry.png"),
              ),
          ],
        ),
      ),
    );
  }

  Color getCellColor(int row, int col) {
    if (path[row][col]) return Colors.yellowAccent;
    if (visited[row][col]) return Colors.cyanAccent.withOpacity(0.7);
    if (walls[row][col]) return Colors.deepPurple.shade900;
    return Colors.black;
  }

/////building////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        elevation: 6,
        shadowColor: Colors.cyanAccent,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.cyanAccent),
          onPressed: () {
            stopExecution = true;
            Navigator.pop(context);
          },
        ),
        title: Text(
          "CYBER MAZE - $selectedAlgorithm",
          style: const TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5),
        ),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              itemCount: gridSize * gridSize,
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridSize,
              ),
              itemBuilder: (context, index) {
                final row = index ~/ gridSize;
                final col = index % gridSize;
                return buildCell(row, col);
              },
            ),
          ),

//CONTROL PANEL//

          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.black,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                const Text("Choose Algorithm",
                    style: TextStyle(color: Colors.cyanAccent)),

                DropdownButton<String>(
                  dropdownColor: Colors.black,
                  value: selectedAlgorithm,
                  style: const TextStyle(color: Colors.cyanAccent),
                  items: ["BFS", "DFS", "A*"]
                      .map((algo) =>
                      DropdownMenuItem(value: algo, child: Text(algo)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedAlgorithm = value!;
                    });
                  },
                ),

                const Text("Adjust Speed",
                    style: TextStyle(color: Colors.cyanAccent)),

                Slider(
                  activeColor: Colors.cyanAccent,
                  value: speed,
                  min: 20,
                  max: 200,
                  divisions: 18,
                  onChanged: (value) {
                    setState(() {
                      speed = value;
                    });
                  },
                ),

                Text("Visited Nodes: $visitedCount",
                    style: const TextStyle(color: Colors.cyanAccent)),
                Text("Path Length: $pathLength",
                    style: const TextStyle(color: Colors.cyanAccent)),
                Text("Execution Time: $executionTime ms",
                    style: const TextStyle(color: Colors.cyanAccent)),

                if (noPathFound)
                  const Text("NO PATH FOUND",
                      style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold)),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton(
                        onPressed: runSelectedAlgorithm,
                        child: const Text("Run")),
                    ElevatedButton(
                        onPressed: () {
                          if (!isRunning) return;
                          setState(() {
                            isPaused = !isPaused;
                          });
                        },
                        child: Text(isPaused ? "Resume" : "Pause")),
                    ElevatedButton(
                        onPressed: () {
                          stopExecution = true;
                          _initializeGrid();
                          setState(() {});
                        },
                        child: const Text("Reset")),
                    ElevatedButton(
                        onPressed: generateRandomWalls,
                        child: const Text("Random")),
                    ElevatedButton(
                        onPressed: clearWalls,
                        child: const Text("Clear")),
                  ],
                ),

                const SizedBox(height: 12),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    pulseController.dispose();
    super.dispose();
  }
}