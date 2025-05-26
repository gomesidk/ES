import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import 'ActivitiesMain.dart';

class Flights extends StatefulWidget {
  const Flights({super.key});

  @override
  State<Flights> createState() => FlightsState();
}

class FlightsState extends State<Flights> {
  String? selectedFlightType;
  final TextEditingController distanceController = TextEditingController();

  bool _isLoading = false;

  final Map<String, double> emissionFactors = {
    'Economical': 0.12,        // 0.12 kg CO2e/pkm — typical economy class average
    'Business class': 0.30,    // ~2.5x economy, in range for business class
    'First class': 0.40,       // higher end for first class
    'Private jet': 1.50,       // typical private jet emission factor
  };

  Future<void> _handleCompleteFlight(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    final flightType = selectedFlightType;
    final distanceText = distanceController.text;

    if (flightType == null || distanceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select flight type and enter distance."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final distance = double.tryParse(distanceText);
    if (distance == null || distance <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid distance."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final factor = emissionFactors[flightType] ?? 0;
    final emission = factor * distance;

    try {
      final firebaseInstance = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        await firebaseInstance
            .collection('users')
            .doc(uid)
            .collection('activities')
            .doc('flights')
            .set({
          'flight_type': FieldValue.arrayUnion([flightType]),
          'distance_km': FieldValue.arrayUnion([distance]),
          'emission': FieldValue.arrayUnion([emission]),
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('flight_emission', emission);

        // Navigate to Home, remove previous routes
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Home()),
              (Route<dynamic> route) => false,
        );

        // Then push Activitiesmain
        Future.delayed(Duration.zero, () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const Activitiesmain()),
          );
        });

      } else {
        debugPrint("No user is currently signed in.");
      }
    } catch (e) {
      debugPrint("Error storing flight data: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF011526),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('UNI GREEN', style: TextStyle(
          color: Colors.greenAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),),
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
        child: _isLoading
            ? const Center(
              child: CircularProgressIndicator(color: Colors.black)
            )
            :  Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Flight",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text("FLIGHT DETAILS", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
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
                          labelText: "Flight type"
                      ),
                      value: selectedFlightType,
                      items: emissionFactors.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedFlightType = value;
                        });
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
                  width: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
                  child: ElevatedButton(
                    onPressed: () => _handleCompleteFlight(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Calculate Footprint",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black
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

