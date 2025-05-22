import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/dashboard/activities/PublicTransportation.dart';
import 'package:unigreen/pages/dashboard/activities/TransportationActivities.dart';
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
    late TransportationState transportationState;

    setUp(() {
      mockFirebaseAuth = MockFirebaseAuth();
      mockFirebaseFirestore = MockFirebaseFirestore();
      mockUser = MockUser();


      // Initialize the PublicTransportationState for testing
      transportationState = TransportationState();

      // Mock the behavior of SharedPreferences
      SharedPreferences.setMockInitialValues({});
    });




    test('Test calculation of public transportation emission footprint', () {
      final selectedVehicleType = 'Small';
      final selectedTripType = 'Urban';
      final selectedFuelType = 'Petrol';
      final distance = 10.0;
      final fuelEfficiency = 20.0;
      final vehicleTypeEmission = TransportationState.emissionFactorsVehicleType[selectedVehicleType] ?? 0;
      final fuelTypeEmission = TransportationState.emissionFactorsFuelType[selectedFuelType] ?? 0;
      final tripTypeEmission = TransportationState.emissionFactorsTripType[selectedTripType] ?? 0;
      final emission = (fuelEfficiency * vehicleTypeEmission) * (fuelTypeEmission + tripTypeEmission);

      expect(emission, 0.5290000000000001);  // Expected emission value for Bus (0.115 * 10 = 1.15)
    });
  });
}
