import 'package:flutter_test/flutter_test.dart';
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
      expect(total, -11);  // Adjust this based on your answer values
    });

    test('Next page should add answer and update progress', () {
      final answer = {'Gas': 3};

      // Test the _nextPage() method behavior
      homeState.NextPage(answer);

      // Verify if the answer is added to the list
      expect(homeState.answers.length, 1);

      // Test if progress has been updated
      expect(homeState.CurrentPage, 1);
      expect(homeState.Progress, 0.125);  // 1/8 = 0.125 progress for 8 questions
    });

  });
}
