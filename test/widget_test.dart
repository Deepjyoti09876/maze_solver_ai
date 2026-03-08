import 'package:flutter_test/flutter_test.dart';
import 'package:maze_solver_ai/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MazeApp());
    expect(find.text('Run BFS'), findsOneWidget);
  });
}