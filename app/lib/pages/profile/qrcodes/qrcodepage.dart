import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QRDisplayPage extends StatefulWidget {
  const QRDisplayPage({super.key});

  @override
  State<QRDisplayPage> createState() => _QRDisplayPageState();
}

class _QRDisplayPageState extends State<QRDisplayPage> {
  String qrData = '';
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _generateQRData(); // generate immediately
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _generateQRData();
    });
  }

  void _generateQRData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final data = jsonEncode({
        'uid': user.uid,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      setState(() {
        qrData = data;
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final containerSize = screenSize.width * 0.75;
    final topOffset = screenSize.height * 0.2;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF011526),
              Color(0xFF012E40),
              Color(0xFF025959),
              Color(0xFF02735E),
              Color(0xFF038C65),
            ],
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: topOffset),
            Center(
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: Container(
                  width: containerSize,
                  height: containerSize,
                  padding: const EdgeInsets.all(24),
                  child: qrData.isNotEmpty
                      ? QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: containerSize - 48,
                  )
                      : const Center(child: CircularProgressIndicator()),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Center(
              child: Text(
                'This is your QR code',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

