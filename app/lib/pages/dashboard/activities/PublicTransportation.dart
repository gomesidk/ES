import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import 'ActivitiesMain.dart';

class PublicTransportation extends StatefulWidget {
  const PublicTransportation({super.key});

  @override
  State<PublicTransportation> createState() => PublicTransportationState();
}

class PublicTransportationState extends State<PublicTransportation> {
  String? selectedType;
  final TextEditingController distanceController = TextEditingController();
  bool _isLoading = false;

  static const Map<String, double> emissionFactors = {
    'Bus': 0.105,           // Diesel or gas buses average
    'Train': 0.041,         // Electric or diesel trains, lower per passenger
    'Subway/Metro': 0.065,  // Urban electric metros
    'Tram': 0.060,          // Light rail/tram emissions
  };

  Future<void> _handleSubmit(BuildContext context) async {
    setState(() => _isLoading = true);

    final type = selectedType;
    final distanceText = distanceController.text.trim();

    if (type == null || distanceText.isEmpty) {
      _showSnackBar("Please select a transport type and enter the distance.");
      setState(() => _isLoading = false);
      return;
    }

    final distance = double.tryParse(distanceText);
    if (distance == null || distance <= 0) {
      _showSnackBar("Please enter a valid positive number for distance.");
      setState(() => _isLoading = false);
      return;
    }

    final emission = (emissionFactors[type] ?? 0) * distance;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint("No user signed in.");
        return;
      }

      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .doc('public-transportation');

      await docRef.set({
        'public_transport_type': FieldValue.arrayUnion([type]),
        'distance_km': FieldValue.arrayUnion([distance]),
        'emission': FieldValue.arrayUnion([emission]),
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('public_transportation_emission', emission);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const Home()),
            (_) => false,
      );

      Future.delayed(Duration.zero, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const Activitiesmain()),
        );
      });
    } catch (e) {
      debugPrint("Error saving public transport activity: $e");
      _showSnackBar("Failed to save data. Try again.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF011526),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'UNI GREEN',
          style: TextStyle(
            color: Colors.greenAccent,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.greenAccent),
      ),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Public Transport",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "PUBLIC TRANSPORT DETAILS",
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: "Transport type",
                      ),
                      value: selectedType,
                      items: emissionFactors.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => selectedType = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: distanceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Distance (km)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => _handleSubmit(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    )
                        : const Text(
                      "Calculate Footprint",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
