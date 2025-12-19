import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Agar file nahi hai to ye bhi bana lo
class MyAppState extends ChangeNotifier {
  int score = 0;

  void incrementScore() {
    score++;
    notifyListeners();
  }
}

// Main App Widget
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Live Score App')),
      body: Center(
        child: Consumer<MyAppState>(
          builder: (context, appState, child) {
            return Text('Score: ${appState.score}');
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Provider.of<MyAppState>(context, listen: false).incrementScore();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Wrap MyApp with ChangeNotifierProvider for testing
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MyAppState(),
        child: MaterialApp(
          home: MyApp(),
        ),
      ),
    );

    // Wait for widgets to build
    await tester.pumpAndSettle();

    // Verify that our counter starts at 0.
    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Score: 1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('Score: 0'), findsNothing);
    expect(find.text('Score: 1'), findsOneWidget);
  });
}
