import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';  // Import flutter_test package
import 'package:unigreen/pages/quizz/home.dart';  // Update the import path

void main() {
  group('HomeQuiz Unit Tests', () {
    late HomeState homeState;

    setUp(() {
      // Initialize the state
      homeState = HomeState();

      // Add mock data for testing
      homeState.answers = [
        {'1-2 people': 1},
        {'1-2 bedrooms': 1},
        {'Gas': 3},
        {'Solar': -5},
        {'Yes, 100%': -5},
        {'Yes': -5},
        {'Below 14C': 1},
        {'Less than 1,000 kWh': 1}
      ];
    });

    test('Calculate total score correctly', () {
      // Test if the total score is correctly calculated
      final total = homeState.CalculateTotal();
      expect(total, -8);  // Adjust this based on your answer values
    });

    testWidgets('Next page should add answer and update progress', (WidgetTester tester) async {
      // Initialize HomeState and set up answers
      final homeState = HomeState();

      // Add some mock answers
      homeState.answers = [
        {'1-2 people': 1},
        {'1-2 bedrooms': 1},
        {'Gas': 3},
        {'Solar': -5},
        {'Yes, 100%': -5},
        {'Yes': -5},
        {'Below 14C': 1},
        {'Less than 1,000 kWh': 1}
      ];

      final answer = {'Gas': 3};

      // Build the widget tree and ensure the widget is properly initialized
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: HomeQuiz(),  // This triggers the widget lifecycle
        ),
      ));

      // Now call the NextPage method
      await homeState.NextPage(answer);

      // Ensure all asynchronous operations are completed and the widget has settled
      await tester.pumpAndSettle();  // Wait for all animations, setState, etc.

      // Verify that the answer was added to the list
      expect(homeState.answers.length, 9);

      // Check that CurrentPage has been incremented to 1
      expect(homeState.CurrentPage, 1);

      // Check that progress is correctly updated
      expect(homeState.Progress, 0.125);  // Assuming 8 questions, 1/8 = 0.125 progress
    });
  });
}
