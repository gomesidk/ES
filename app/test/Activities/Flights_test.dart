import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/activities/Flights.dart';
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
  group('Flight Activities Tests', () {
    late MockFirebaseAuth mockFirebaseAuth;
    late MockFirebaseFirestore mockFirebaseFirestore;
    late MockUser mockUser;
    late FlightsState flightsState;

    setUp(() {
      mockFirebaseAuth = MockFirebaseAuth();
      mockFirebaseFirestore = MockFirebaseFirestore();
      mockUser = MockUser();



      // Initialize the FlightsState for testing
      flightsState = FlightsState();

      // Mock the behavior of SharedPreferences
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Test that the button is enabled when valid inputs are provided', (WidgetTester tester) async {
      // Build the Flights page widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Flights(),
          ),
        ),
      );

      // Enter a valid flight type and distance
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Economical').last);  // Select 'Economical' flight type
      await tester.pumpAndSettle();

      final distanceField = find.byType(TextField);
      await tester.enterText(distanceField, '1000');  // Enter a valid distance (1000 km)

      // Ensure the button is enabled after valid input
      final ElevatedButton button = tester.widget(find.byType(ElevatedButton));
      expect(button.onPressed, isNotNull);  // The button should be enabled
    });



    test('Test calculation of emission footprint', () {
      final flightType = 'Economical';
      final distance = 1000.0;  // 1000 km
      final factor = flightsState.emissionFactors[flightType] ?? 0;

      final emission = factor * distance;

      expect(emission, 120.0);  // Expected emission value for Economical flight type
    });
  });
}
