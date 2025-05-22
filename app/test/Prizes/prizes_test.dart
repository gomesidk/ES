import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/profile/qrcodes/scannerpage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  group('QRScannerPage Widget Tests', () {
    late QRScannerPageState qrScannerPageState;

    // Set up the test environment
    setUp(() {
      qrScannerPageState = QRScannerPageState();
    });




    test('Test invalid QR scan', () {
      final invalidRawData = '{"uid": "", "timestamp": ${DateTime.now().millisecondsSinceEpoch}}';

      // Simulate invalid scan
      qrScannerPageState.handleQRScan(invalidRawData);

      // Check if error message is shown
      expect(qrScannerPageState.showMessage("Invalid or expired QR code"), false);
    });
  });
}
