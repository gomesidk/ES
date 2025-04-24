import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/quizz/consumption.dart';  // Adjust the import path

void main() {
  group('StuffQuiz Unit Tests', () {
    late consumptionState stuffState;

    setUp(() {
      // Initialize the state
      stuffState = consumptionState();

      // Add mock data for testing
      stuffState.answers = [
        {'Very rarely (less than once per season)': 1},
        {'Sustainable or second-hand brands': -5},
        {'I try to repair or reuse them': -5},
        {'I try to repair or reuse them': -5}, // Invalid question; should be removed
        {'Once a year or less': 1},
        {'Always': -5},
        {'Always': -5},
        {'I prefer long-lasting, durable products': -5}
      ];
    });

    test('Calculate total score correctly', () {
      // Test if the total score is correctly calculated
      final total = stuffState.CalculateTotal();
      expect(total, -29);  // Adjust this based on your answer values
    });

    test('Next page should add answer and update progress', () {
      final answer = {'Very rarely (less than once per season)': 1};

      // Test the _nextPage() method behavior
      stuffState.NextPage(answer);

      // Verify if the answer is added to the list
      expect(stuffState.answers.length, 1);

      // Test if progress has been updated
      expect(stuffState.CurrentPage, 1);
      expect(stuffState.Progress, 0.125);  // 1/8 = 0.125 progress for 8 questions
    });

  });
}
