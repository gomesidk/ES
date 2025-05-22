import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => QRScannerPageState();
}

class QRScannerPageState extends State<QRScannerPage> {
  final _eventIdController = TextEditingController();

  Map<String, dynamic>? _eventData;
  bool _isLoadingEvent = false;
  bool _isProcessingScan = false;
  bool _showSuccess = false;

  Future<void> _loadEventData() async {
    final input = _eventIdController.text.trim();
    if (input.isEmpty || int.tryParse(input) == null) {
      showMessage("Please enter a valid numeric Event ID.");
      return;
    }

    final eventId = int.parse(input);

    setState(() {
      _isLoadingEvent = true;
      _eventData = null; // reset previous event
      _showSuccess = false;
    });

    try {
      final eventQuery = await FirebaseFirestore.instance
          .collection('events')
          .where('id', isEqualTo: eventId)
          .limit(1)
          .get();

      if (eventQuery.docs.isEmpty) {
        showMessage("Event ID not found.");
        setState(() {
          _eventData = null;
        });
      } else {
        setState(() {
          _eventData = eventQuery.docs.first.data();
        });
        showMessage("Event loaded! You can now scan QR codes.");
      }
    } catch (e) {
      showMessage("Failed to load event. Try again.");
    } finally {
      setState(() => _isLoadingEvent = false);
    }
  }

  Future<void> handleQRScan(String rawData) async {
    if (_isProcessingScan || _eventData == null) return;
    _isProcessingScan = true;

    try {
      final decoded = jsonDecode(rawData);
      final uid = decoded['uid'];
      final timestamp = decoded['timestamp'];

      final now = DateTime.now().millisecondsSinceEpoch;
      final isRecent = (now - timestamp) <= 60000; // 60 seconds

      if (!isRecent || uid == null || uid is! String || uid.isEmpty) {
        showMessage("Invalid or expired QR code");
        return;
      }

      final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
      final eventId = _eventData!['id'];

      // Check if participation with this event ID already exists
      final participationQuery = await userRef
          .collection('participations')
          .where('event_id', isEqualTo: eventId)
          .limit(1)
          .get();

      if (participationQuery.docs.isNotEmpty) {
        // Already participated in this event
        showMessage("This QR code has already been scanned for this event.");
        return;
      }

      // Add points to user
      await userRef.update({
        'points': FieldValue.increment(_eventData!['points'] ?? 0),
      });

      // Prepare event copy for participations, include event_id
      final eventCopy = Map<String, dynamic>.from(_eventData!);
      // Ensure event_id is stored
      eventCopy['event_id'] = eventCopy['id'];
      eventCopy.remove('id');
      eventCopy['timestamp'] = FieldValue.serverTimestamp();

      await userRef.collection('participations').add(eventCopy);

      setState(() => _showSuccess = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _showSuccess = false);

      showMessage("Points added and participation recorded!");
    } catch (e) {
      showMessage("Failed to process QR code");
    } finally {
      await Future.delayed(const Duration(seconds: 2));
      _isProcessingScan = false;
    }
  }

  bool showMessage(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _eventIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final topOffset = screenSize.height * 0.2;
    final scannerSize = screenSize.width * 0.75;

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
        child: Stack(
          children: [
            // Show centered Event ID input if event NOT loaded
            if (_eventData == null)
              Column(
                children: [
                  SizedBox(height: topOffset + 75),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Enter Event ID",
                            style: TextStyle(color: Colors.white, fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _eventIdController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white12,
                              hintText: "Event ID",
                              hintStyle: const TextStyle(color: Colors.white54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              suffixIcon: _isLoadingEvent
                                  ? const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                              )
                                  : IconButton(
                                icon: const Icon(Icons.check_circle_outline,
                                    color: Colors.tealAccent),
                                onPressed: _isLoadingEvent ? null : _loadEventData,
                              ),
                            ),
                            onSubmitted: (_) => _loadEventData(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

          // Show positioned event info + QR scanner if event loaded
          if (_eventData != null)

            Column(
              children: [
                SizedBox(height: topOffset),
                Center(
                  child: SizedBox(
                    width: scannerSize,
                    height: scannerSize,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          MobileScanner(
                            onDetect: (capture) {
                              final barcodes = capture.barcodes;
                              for (final barcode in barcodes) {
                                final raw = barcode.rawValue;
                                if (raw != null) {
                                  handleQRScan(raw);
                                  break;
                                }
                              }
                            },
                          ),
                          if (_showSuccess)
                            const Icon(Icons.check_circle,
                                color: Colors.greenAccent, size: 80),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    "Event: ${_eventData!['title'] ?? _eventData!['name'] ?? 'Unnamed Event'}\nPoints per scan: ${_eventData!['points'] ?? 0}",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
