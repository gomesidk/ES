import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import 'ActivitiesMain.dart';

class Food extends StatefulWidget {
  const Food({super.key});

  @override
  State<Food> createState() => FoodState();
}

class FoodState extends State<Food> {
  String? selectedMealType;
  final TextEditingController quantityController = TextEditingController();

  bool _isLoading = false;

  final Map<String, double> emissionFactors = {
    'Beef': 27.0,        // High emissions: methane from cows, feed, land use
    'Pork': 12.1,        // Moderate emissions
    'Chicken': 6.9,      // Lower than pork/beef due to feed conversion efficiency
    'Fish': 6.1,         // Wild caught can be lower, farmed varies
    'Vegetarian': 2.0,   // Plant-based diet with some animal products (eggs/dairy)
    'Vegan': 1.5,        // Strictly plant-based, lower footprint
  };

  Future<void> _handleComplete(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final mealType = selectedMealType;
      final quantityText = quantityController.text;

      if (mealType == null || quantityText.isEmpty) {
        _showError("Please select a meal type and enter quantity.");
        return;
      }

      final quantity = double.tryParse(quantityText);
      if (quantity == null || quantity <= 0) {
        _showError("Please enter a valid quantity.");
        return;
      }

      final factor = emissionFactors[mealType] ?? 0;
      final emission = factor * quantity;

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
          'meal_type': FieldValue.arrayUnion([mealType]),
          'quantity': FieldValue.arrayUnion([quantity]),
          'emission': FieldValue.arrayUnion([emission]),
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('food_emission', emission);

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Home()),
              (Route<dynamic> route) => false,
        );

        Future.delayed(Duration.zero, () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const Activitiesmain()),
          );
        });
      } else {
        debugPrint("No user is currently signed in.");
      }
    } catch (e) {
      debugPrint("Error storing food data: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
    setState(() {
      _isLoading = false;
    });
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
        )),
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
            ? const Center(child: CircularProgressIndicator(color: Colors.black))
            : Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Food Consumption",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                "MEAL DETAILS",
                style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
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
                        labelText: "Meal Type",
                      ),
                      value: selectedMealType,
                      items: emissionFactors.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedMealType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity (kg)',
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
                    onPressed: () => _handleComplete(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Calculate Footprint", style: TextStyle(fontWeight: FontWeight.bold)),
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