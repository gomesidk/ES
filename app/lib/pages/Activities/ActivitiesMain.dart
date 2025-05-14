import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Flights.dart';
import 'Food.dart';
import 'PublicTransportation.dart';
import 'TransportationActivities.dart';

class Activitiesmain extends StatelessWidget {
  const Activitiesmain({super.key});

  Future<void> _handleCompleteQuiz(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    bool allCategoriesCompleted = prefs.containsKey('Flights') &&
        prefs.containsKey('Food') &&
        prefs.containsKey('Public Transportations') &&
        prefs.containsKey('Transportation');

    if (!allCategoriesCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all quizzes before proceeding."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("No user signed in.");
        return;
      }

      final uid = user.uid;
      final firebaseInstance = FirebaseFirestore.instance;
      final quizCollection = await firebaseInstance
          .collection('users')
          .doc(uid)
          .collection('quiz')
          .get();

      double total = 0;
      int count = 0;

      for (var doc in quizCollection.docs) {
        doc.data().forEach((key, value) {
          if (value is num) {
            total += value.toDouble();
            count++;
          }
        });
      }

      if (count == 4) {
        double average = total / 4;

        await firebaseInstance
            .collection('users')
            .doc(uid)
            .update({'carbon_score': average});

        await prefs.setBool('isFirstTimeUser', false);

        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        print("Not all quiz documents found.");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Some quiz data is missing or incorrect."),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      print("Error calculating average: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error completing quiz: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF011526),
      appBar: AppBar(
        title: const Text(
          "UNI GREEN",
          style: TextStyle(
            color: Colors.greenAccent,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.report_gmailerrorred),
          ),
        ],
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.greenAccent),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Daily Activities',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Divider(color: Colors.white),
              const SizedBox(height: 20),
              // Grid View for Daily Activities
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    activityButton('Transportation', Icons.directions_car, const Transportationactivities(), context),
                    activityButton('Food', Icons.fastfood, const Food(), context),
                    activityButton('Public Transport', Icons.directions_bus, const Publictransportation(), context),
                    activityButton('Flight', Icons.airplanemode_active, const Flights(), context),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleCompleteQuiz(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Complete Quiz"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget activityButton(String title, IconData icon, Widget page, BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.blue),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
