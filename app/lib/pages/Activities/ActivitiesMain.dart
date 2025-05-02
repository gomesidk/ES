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
        // Assuming each doc has only one key-value pair (e.g., 'transportation': 42)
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Quizzes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      quizButton(context, 'Flights', const Flights()),
                      quizButton(context, 'Food', const Food()),
                      quizButton(context, 'Public Transportation', const Publictransportation()),
                      quizButton(context, 'Transportation', const Transportationactivities()),
                    ],
                  ),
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

  Widget quizButton(BuildContext context, String title, Widget page) {
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        children: [
          const Icon(Icons.arrow_right),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
