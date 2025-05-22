import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/widgets/widget_prize.dart';

void main() {
  group('PrizeWidget Tests', () {
    testWidgets('Test if Claim Prize button is shown when points are enough', (WidgetTester tester) async {
      const prizeName = 'Passe Geral Queima';
      const pointsNeeded = 2000;
      const currentPoints = 2500;

      // A simple callback function to test if it's called
      bool isClaimCalled = false;
      void onClaim(String prizeName, int pointsNeeded) {
        isClaimCalled = true;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrizeWidget(
              prizeName: prizeName,
              pointsNeeded: pointsNeeded,
              currentPoints: currentPoints,
              onClaim: onClaim,
            ),
          ),
        ),
      );

      // Verify that the Claim Prize button is displayed
      expect(find.text('Claim Prize'), findsOneWidget);

      // Tap the button and check if the callback was called
      await tester.tap(find.text('Claim Prize'));
      expect(isClaimCalled, true);
    });

    testWidgets('Test if Claim Prize button is not shown when points are not enough', (WidgetTester tester) async {
      const prizeName = 'Passe Geral Queima';
      const pointsNeeded = 2000;
      const currentPoints = 1500;

      // A simple callback function to test if it's called
      bool isClaimCalled = false;
      void onClaim(String prizeName, int pointsNeeded) {
        isClaimCalled = true;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrizeWidget(
              prizeName: prizeName,
              pointsNeeded: pointsNeeded,
              currentPoints: currentPoints,
              onClaim: onClaim,
            ),
          ),
        ),
      );

      // Verify that the Claim Prize button is not shown
      expect(find.text('Claim Prize'), findsNothing);

      // Ensure that the callback is not called
      expect(isClaimCalled, false);
    });



    testWidgets('Test if onClaim is called with correct prize name and points on button press', (WidgetTester tester) async {
      const prizeName = 'Passe Geral Queima';
      const pointsNeeded = 2000;
      const currentPoints = 2500;

      String? claimedPrizeName;
      int? claimedPointsNeeded;

      void onClaim(String prizeName, int pointsNeeded) {
        claimedPrizeName = prizeName;
        claimedPointsNeeded = pointsNeeded;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrizeWidget(
              prizeName: prizeName,
              pointsNeeded: pointsNeeded,
              currentPoints: currentPoints,
              onClaim: onClaim,
            ),
          ),
        ),
      );

      // Tap the "Claim Prize" button
      await tester.tap(find.text('Claim Prize'));
      await tester.pump();

      // Verify that the onClaim callback was called with the correct arguments
      expect(claimedPrizeName, prizeName);
      expect(claimedPointsNeeded, pointsNeeded);
    });
  });
}
