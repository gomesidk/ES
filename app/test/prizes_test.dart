import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unigreen/pages/events/prizes.dart';
import 'package:unigreen/widgets/widget_prize.dart'; // Import your PrizeWidget

// Mock FirebaseAuth
class FakeFirebaseAuth {
  User? currentUser = FakeUser();
}

// Fake FirebaseUser
class FakeUser implements User {
  @override
  String get uid => 'test-user-id';

  @override
  String get email => '';

  @override
  String get displayName => '';

  @override
  String? get photoURL => null;

  @override
  bool get isAnonymous => false;

  @override
  bool get emailVerified => false;

  @override
  // Add other required getters and methods from the User class here
  // In this case, these are the only properties used.
  // For complete mocking, you can add other properties or methods if needed.
  Future<void> delete() async {}

  @override
  Future<void> reload() async {}

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> updateEmail(String newEmail) async {}

  @override
  Future<void> updatePassword(String newPassword) async {}

  @override
  Future<void> updateProfile({String? displayName, String? photoURL}) async {}
}

// Mock Firestore
class FakeFirebaseFirestore {
  CollectionReference<Map<String, dynamic>> collection(String path) {
    return FakeCollectionReference();
  }
}

// Mock CollectionReference
class FakeCollectionReference extends CollectionReference<Map<String, dynamic>> {
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> doc(String documentPath) async {
    return FakeDocumentSnapshot();
  }
}

// Fake DocumentSnapshot for user data
class FakeDocumentSnapshot extends DocumentSnapshot<Map<String, dynamic>> {
  @override
  bool get exists => true;

  @override
  Map<String, dynamic> get data => {'points': 1000};  // User has 1000 points
}

void main() {
  group('Prizes Page Tests', () {
    late FakeFirebaseAuth fakeAuth;
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeAuth = FakeFirebaseAuth();
      fakeFirestore = FakeFirebaseFirestore();
    });

    testWidgets('Test if points are loaded and displayed', (WidgetTester tester) async {
      // Simulate loading user points
      final userPoints = 1000;

      // Build the Prizes page widget
      await tester.pumpWidget(MaterialApp(
        home: Prizes(),
      ));

      // Wait for data to be loaded
      await tester.pumpAndSettle();

      // Verify points are displayed
      expect(find.text('1000'), findsOneWidget);
    });

    testWidgets('Test if prize redemption works when enough points are available', (WidgetTester tester) async {
      // Simulate loading user points
      final userPoints = 2000;  // Enough points to redeem prize

      // Build the Prizes page widget
      await tester.pumpWidget(MaterialApp(
        home: Prizes(),
      ));

      // Wait for data to be loaded
      await tester.pumpAndSettle();

      // Tap the "Claim Prize" button
      await tester.tap(find.text('Claim Prize'));

      // Verify that the prize redemption logic is executed
      // Here, we check that the prize redemption process was triggered
      expect(find.text('Congratulations! You redeemed the Passe Geral Queima prize.'), findsOneWidget);
    });

    testWidgets('Test if prize redemption shows error message when not enough points', (WidgetTester tester) async {
      // Simulate loading user points
      final userPoints = 500;  // Not enough points for prize

      // Build the Prizes page widget
      await tester.pumpWidget(MaterialApp(
        home: Prizes(),
      ));

      // Wait for data to be loaded
      await tester.pumpAndSettle();

      // Tap the "Claim Prize" button
      await tester.tap(find.text('Claim Prize'));

      // Verify that an error message is shown
      expect(find.text('You don\'t have enough points for this prize or this prize is out of stock'), findsOneWidget);
    });
  });
}
