import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unigreen/pages/dashboard/quizz/diet.dart'; // Adjust the path as needed
import 'package:mockito/mockito.dart';

// Mock class for SharedPreferences
class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  // Ensure Flutter binding is initialized before running tests
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DietQuiz Tests', () {
    late DietState dietState;
    late MockSharedPreferences mockSharedPreferences;

    setUp(() async {
      // Initialize mock SharedPreferences
      mockSharedPreferences = MockSharedPreferences();

      // Create instance of the DietState
      dietState = DietState();

      // Add sample data for tests
      dietState.answers = [
        {'Every day': 5},
        {'Every day': -5},
        {'Every day': -5},
        {'Vegetarian/Vegan': -10},
        {'I always try to reuse or compost': -5},
        {'Every day': 5},
        {'Everyday': -5},
        {'Everyday': 5}
      ];

    });

    test('Calculate total score correctly', () {
      // Test if the total is calculated correctly
      final total = dietState.CalculateTotal();
      expect(total, -15);  // The expected value (adjust based on your logic)
    });


  });
}
