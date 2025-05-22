import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/activities/Food.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mocking FirebaseAuth and FirebaseFirestore
class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockUser extends Mock implements User {}

class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}

class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  group('Food Activities Tests', () {
    late MockFirebaseAuth mockFirebaseAuth;
    late MockFirebaseFirestore mockFirebaseFirestore;
    late MockUser mockUser;
    late FoodState foodState;

    setUp(() {
      mockFirebaseAuth = MockFirebaseAuth();
      mockFirebaseFirestore = MockFirebaseFirestore();
      mockUser = MockUser();



      // Initialize the FoodState for testing
      foodState = FoodState();

      // Mock the behavior of SharedPreferences
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Test that the button is enabled when valid inputs are provided', (WidgetTester tester) async {
      // Build the Food page widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Food(),
          ),
        ),
      );

      // Enter a valid meal type and quantity
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beef').last);  // Select 'Beef' meal type
      await tester.pumpAndSettle();

      final quantityField = find.byType(TextField);
      await tester.enterText(quantityField, '2');  // Enter a valid quantity (2 kg)

      // Ensure the button is enabled after valid input
      final ElevatedButton button = tester.widget(find.byType(ElevatedButton));
      expect(button.onPressed, isNotNull);  // The button should be enabled
    });



    test('Test calculation of food emission footprint', () {
      final mealType = 'Beef';
      final quantity = 2.0;  // 2 kg
      final factor = foodState.emissionFactors[mealType] ?? 0;

      final emission = factor * quantity;

      expect(emission, 54.0);  // Expected emission value for Beef (27 * 2 = 54)
    });
  });
}
