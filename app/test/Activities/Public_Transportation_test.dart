import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/activities/PublicTransportation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mockito/mockito.dart';

// Mocking FirebaseAuth and FirebaseFirestore
class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockUser extends Mock implements User {}

class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}

void main() {
  group('PublicTransportation Activities Tests', () {
    late MockFirebaseAuth mockFirebaseAuth;
    late MockFirebaseFirestore mockFirebaseFirestore;
    late MockUser mockUser;
    late PublicTransportationState publicTransportationState;

    setUp(() {
      mockFirebaseAuth = MockFirebaseAuth();
      mockFirebaseFirestore = MockFirebaseFirestore();
      mockUser = MockUser();



      // Initialize the PublicTransportationState for testing
      publicTransportationState = PublicTransportationState();

      // Mock the behavior of SharedPreferences
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Test that the button is enabled when valid inputs are provided', (WidgetTester tester) async {
      // Build the PublicTransportation page widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PublicTransportation(),
          ),
        ),
      );

      // Enter a valid transport type and distance
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bus').last);  // Select 'Bus' transport type
      await tester.pumpAndSettle();

      final quantityField = find.byType(TextField);
      await tester.enterText(quantityField, '10');  // Enter a valid distance (10 km)

      // Ensure the button is enabled after valid input
      final ElevatedButton button = tester.widget(find.byType(ElevatedButton));
      expect(button.onPressed, isNotNull);  // The button should be enabled
    });



    test('Test calculation of public transportation emission footprint', () {
      final transportType = 'Bus';
      final distance = 10.0;  // 10 km
      final factor = PublicTransportationState.emissionFactors[transportType] ?? 0;

      final emission = factor * distance;

      expect(emission, 1.1500000000000001);  // Expected emission value for Bus (0.115 * 10 = 1.15)
    });
  });
}
