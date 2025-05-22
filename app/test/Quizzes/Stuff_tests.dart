import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/quizz/consumption.dart';  // Adjust the import path

void main() {
  group('StuffQuiz Unit Tests', () {
    late consumptionState consumptionnState;

    setUp(() {
      // Initialize the state
      consumptionnState = consumptionState();

      // Add mock data for testing
      consumptionnState.answers = [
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
      final total = consumptionnState.CalculateTotal();
      expect(total, -28);  // Adjust this based on your answer values
    });



  });
}