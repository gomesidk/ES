import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/quizz/transportation.dart';  // Adjust the import path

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


  });
}