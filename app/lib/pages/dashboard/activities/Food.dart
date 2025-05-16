import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ActivitiesMain.dart';

class Food extends StatefulWidget {
  const Food({super.key});

  @override
  State<Food> createState() => FoodState();
}
//hufir
class FoodState extends State<Food> {
  String? selectedFoodType;
  String? selectedSourceType;
  String? selectedTransportType;

  final TextEditingController distanceController = TextEditingController();

  final Map<String, double> emissionFactorsFoodType = {
    'Fruits': 0.115,
    'Vegetables': 0.181,
    'Dairy': 0.311,
    'Grains': 0.1,
  };

  final Map<String, double> emissionFactorsSourceType = {
    'Local (<100 Km)': 0.115,
    'Regional (100 - 500 Km)': 0.181,
    'National (500 - 3000 Km)': 0.311,
    'International (>3000 Km)': 0.1,
  };

  final Map<String, double> emissionFactorsTransportType = {
    'Road': 0.115,
    'Rail': 0.181,
    'Air': 0.311,
    'Ship': 0.1,
  };

  Future<void> _handleCompleteFlight(BuildContext context) async {
    final foodType = selectedFoodType;
    final sourceType = selectedSourceType;
    final transportType = selectedTransportType;
    final distanceText = distanceController.text;

    if (foodType == null || distanceText.isEmpty) {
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

    final foodTypeEmission = emissionFactorsFoodType[foodType] ?? 0;
    final sourceTypeEmission = emissionFactorsSourceType[sourceType] ?? 0;
    final transportTypeEmission = emissionFactorsTransportType[transportType] ?? 0;
    final emission = (foodTypeEmission + sourceTypeEmission + transportTypeEmission) * distance;

    try {
      final firebaseInstance = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        await firebaseInstance
            .collection('users')
            .doc(uid)
            .collection('activities')
            .doc('food')
            .set({
          'food_type': foodType,
          'amount': distance,
          'source_type': sourceType,
          'transport_type': transportType,
          'emission': emission,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('flight_emission', emission);

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Activitiesmain()),
              (Route<dynamic> route) => false,
        );
      } else {
        debugPrint("No user is currently signed in.");
      }
    } catch (e) {
      debugPrint("Error storing flight data: $e");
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Food",
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text("FOOD DETAILS", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Food type"
                      ),
                      value: selectedFoodType,
                      items: emissionFactorsFoodType.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedFoodType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Source Type"
                      ),
                      value: selectedSourceType,
                      items: emissionFactorsSourceType.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedSourceType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Transport Type"
                      ),
                      value: selectedTransportType,
                      items: emissionFactorsTransportType.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedTransportType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: distanceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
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

