import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/quizz/transportation.dart';  // Adjust the import path

void main() {
  group('Transportation Quiz Unit Tests', () {
    late TransportationState transportationState;

    setUp(() {
      // Initialize the state
      transportationState = TransportationState();

      // Set up mock answers (you can customize this)
      transportationState.answers = [
        {'Every day': 5},
        {'Every day': 5},
        {'Everyday': 5},
        {'Every day': 10},
        {'Never': 0},
        {'None': 0},
        {'Gasoline': 6},
        {'Small car (under 1,000cc)': 3},
        {'share the ride with other people': 3}
      ];
    });

    test('Calculate total score correctly', () {
      // Test if the total score is correctly calculated
      final total = transportationState.CalculateTotal();
      expect(total, 37);  // Adjust this based on your answer values
    });

    test('Next page should add answer and update progress', () {
      final answer = {'Every day': 5};

      // Test the _nextPage() method behavior
      transportationState.NextPage(answer);

      // Verify if the answer is added to the list
      expect(transportationState.answers.length, 1);

      // Test if progress has been updated
      expect(transportationState.CurrentPage, 1);
      expect(transportationState.Progress, 0.125);  // 1/8 = 0.125 progress for 8 questions
    });

    test('Result is stored correctly when all questions are answered', () {
      final answer = {'Every day': 5};
      final total = transportationState.CalculateTotal();

      // Simulate answering all questions
      transportationState.answers = List.generate(transportationState.questions.length, (_) => answer);

      // Store the result
      transportationState.NextPage(answer);

      // Check if the final score is correctly calculated and "stored" in the result
      expect(transportationState.answers.length, transportationState.questions.length);
    });
  });
}
