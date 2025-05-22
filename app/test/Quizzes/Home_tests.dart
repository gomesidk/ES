import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/quizz/home.dart';  // Update the import path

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



  });
}