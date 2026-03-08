# CYBER MAZE – AI Pathfinding Visualizer

A Flutter-based interactive maze solving application that visually demonstrates popular AI pathfinding algorithms such as **BFS**, **DFS**, and **A\***.  
The application allows users to create custom mazes, generate random obstacles, and watch how different algorithms explore the grid to find the shortest path.

This project was built as part of an **Artificial Intelligence / Algorithm Visualization Project**.

---

## Features

- Interactive grid-based maze
- Real-time visualization of pathfinding algorithms
- Algorithms implemented:
  - Breadth First Search (BFS)
  - Depth First Search (DFS)
  - A* Search Algorithm
- Animated character navigation (Jerry searching for Cheese)
- Adjustable algorithm speed
- Random maze generation
- Manual obstacle placement
- Performance metrics display:
  - Visited Nodes
  - Path Length
  - Execution Time
- Reset and clear maze functionality
- Clean cyber-themed UI

---

## Application Demo

Start Position → **Jerry (Agent)**  
Goal Position → **Cheese (Target)**

The agent explores the grid and finds the optimal path depending on the selected algorithm.

---

## Technologies Used

- Flutter
- Dart
- Android SDK
- Material UI
- Pathfinding Algorithms

---

## Algorithms Explained

### Breadth First Search (BFS)
BFS explores the maze **level by level**, ensuring the shortest path is found in an unweighted grid.

### Depth First Search (DFS)
DFS explores **as deep as possible** along one branch before backtracking.  
It does not guarantee the shortest path but demonstrates depth-based exploration.

### A* Search Algorithm
A* uses a **heuristic function** to estimate the distance to the goal and efficiently find the shortest path.

Formula:
f(n) = g(n) + h(n)

Where:
- g(n) = cost from start to node
- h(n) = estimated cost to goal

---

## Project Structure
maze_solver_ai
│
├── android
├── assets
│ ├── smoljerry.png
│ └── smolcheese.png
│
├── lib
│ └── main.dart
│
├── pubspec.yaml
└── README.md


---

## How to Run the Project

### 1. Clone Repository
git clone https://github.com/Deepjyoti09876/maze_solver_ai.git


### 2. Navigate to Project
cd maze_solver_ai


### 3. Install Dependencies
flutter pub get


### 4. Run the Application
flutter run


---

## Build APK

To generate an installable APK:
flutter build apk


Output file location:
build/app/outputs/flutter-apk/app-release.apk


---

## Future Improvements

- Additional maze generation algorithms
- Dijkstra algorithm visualization
- Algorithm comparison mode
- Performance charts
- Dark/Light theme switch
- Mobile gesture controls

---

## Author

**Deepjyoti**

GitHub  
https://github.com/Deepjyoti09876

---

## License

This project is created for educational and demonstration purposes.
