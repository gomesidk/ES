import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import 'ActivitiesMain.dart';

class Transportation extends StatefulWidget {
  const Transportation({super.key});

  @override
  State<Transportation> createState() => TransportationState();
}

class TransportationState extends State<Transportation> {
  String? selectedVehicleType;
  String? selectedFuelType;
  String? selectedTripType;
  final TextEditingController distanceController = TextEditingController();
  final TextEditingController fuelEfficiencyController = TextEditingController();
  int passengers = 1;

  bool _isLoading = false;


  static const Map<String, double> emissionFactorsVehicleType = {
    'Small': 0.12,           // small cars
    'Medium': 0.18,          // mid-size cars
    'Large car/SUV': 0.25,   // SUVs and large cars
    'Electric vehicle': 0.04 // assuming mostly clean electricity
  };

  static const Map<String, double> emissionFactorsFuelType = {
    'Petrol': 1.0,           // petrol factor multiplier
    'Diesel': 0.9,           // diesel factor multiplier, often slightly lower
    'Hybrid': 0.5,           // hybrid assumed lower emissions
    'Electric': 0.1          // very low, depends on electricity source
  };

  static const Map<String, double> emissionFactorsTripType = {
    'Urban': 1.2,            // urban trips often less efficient (stop/start)
    'Highway': 0.8,          // highway driving more efficient
    'Mixed': 1.0,
  };



  Future<void> _handleComplete(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final vehicleType = selectedVehicleType;
      final fuelType = selectedFuelType;
      final tripType = selectedTripType;

      final distanceText = distanceController.text;
      final fuelEficiencyText = fuelEfficiencyController.text;

      if (vehicleType == null || distanceText.isEmpty) {
        _showError("Please select vehicle type and enter distance.");
        return;
      }

      final distance = double.tryParse(distanceText);
      if (distance == null || distance <= 0) {
        _showError("Please enter a valid distance.");
        return;
      }

      final fuelEfficiency = double.tryParse(fuelEficiencyText);
      if (fuelEfficiency == null || fuelEfficiency <= 0) {
        _showError("Please enter a valid fuel efficiency.");
        return;
      }

      final vehicleTypeEmission = emissionFactorsVehicleType[vehicleType] ?? 0;
      final fuelTypeEmission = emissionFactorsFuelType[fuelType] ?? 0;
      final tripTypeEmission = emissionFactorsTripType[tripType] ?? 0;

      final emission = (vehicleTypeEmission ?? 0)  // E_v
          * (fuelTypeEmission ?? 1)                  // M_f
          * (tripTypeEmission ?? 1)                  // M_t
          * distance                                                  // D
          / passengers;                                              // P


      final firebaseInstance = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        await firebaseInstance
            .collection('users')
            .doc(uid)
            .collection('activities')
            .doc('transportation')
            .set({
          'vehicle_type': FieldValue.arrayUnion([vehicleType]),
          'distance_km': FieldValue.arrayUnion([distance]),
          'fuel_type': FieldValue.arrayUnion([fuelType]),
          'trip_type': FieldValue.arrayUnion([tripType]),
          'fuel_efficiency': FieldValue.arrayUnion([fuelEfficiency]),
          'number_passengers': FieldValue.arrayUnion([passengers]),
          'emission': FieldValue.arrayUnion([emission]),
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('public_transportation_emission', emission);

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
      debugPrint("Error storing activity data: $e");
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
            : Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Car Trip",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                  "VEHICLE DETAILS",
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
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
                        labelText: "Vehicle Type",
                      ),
                      value: selectedVehicleType,
                      items: emissionFactorsVehicleType.keys.map((type) {
                        return DropdownMenuItem(
                            value: type,
                            child: Text(type));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedVehicleType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: "Fuel Type",
                      ),
                      value: selectedFuelType,
                      items: emissionFactorsFuelType.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedFuelType = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // TRIP DETAILS
              const Text("TRIP DETAILS",
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: distanceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Distance (km)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: "Trip Type",
                      ),
                      value: selectedTripType,
                      items: emissionFactorsTripType.keys.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedTripType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fuelEfficiencyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Fuel Efficiency (L/100km)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // OCCUPANCY
              const Text("OCCUPANCY",
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Number of passengers:", style: TextStyle(fontSize: 16)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (passengers > 1) {
                              setState(() {
                              passengers--;
                            });// Implement decrease
                            };
                          }
                        ),
                        Text(passengers.toString()),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            setState(() {
                              passengers++;
                            });// Implement increase
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // CALCULATE BUTTON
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

