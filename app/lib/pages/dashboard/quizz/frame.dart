import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'transportation.dart';
import 'home.dart';
import 'diet.dart';
import 'consumption.dart';

class QuizFrame extends StatefulWidget {
  const QuizFrame({super.key});

  @override
  State<QuizFrame> createState() => _QuizFrameState();
}
class _QuizFrameState extends State<QuizFrame> {
  // Estado que guarda quais quizzes estão preenchidos
  final Map<String, bool> _quizStatus = {
    'transportation': false,
    'home': false,
    'diet': false,
    'consumption': false,
  };

  // Quando o ecrã abre, carrega o estado dos quizzes
  @override
  void initState() {
    super.initState();
    _loadQuizStatus();
  }

  // Lê os dados do SharedPreferences e atualiza o mapa _quizStatus
  Future<void> _loadQuizStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _quizStatus.updateAll((key, _) => prefs.containsKey(key));
    });
  }

  Future<void> _handleCompleteQuiz(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    bool allCategoriesCompleted = prefs.containsKey('transportation') &&
        prefs.containsKey('home') &&
        prefs.containsKey('consumption') &&
        prefs.containsKey('diet');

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
          .collection('activities')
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

        await prefs.setBool('showdaily', false);
        await firebaseInstance
            .collection('users')
            .doc(uid)
            .set({'showdaily': false}, SetOptions(merge: true));

        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Some quiz data is missing or incorrect."),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      print("Error completing quiz: $e");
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.greenAccent),
        elevation: 0, // remove sombra, mais limpo
      ),
      body: SafeArea(
        child: Container(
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
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Habits Quiz',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        quizButtonWithStatus(context, 'Transportation', const Transportation(),_quizStatus['transportation']!),
                        quizButtonWithStatus(context, 'Home Activity', const HomeQuiz(),_quizStatus['home']!),
                        quizButtonWithStatus(context, 'Diet', const DietQuiz(),_quizStatus['diet']!),
                        quizButtonWithStatus(context, 'Consumption', const ConsumptionQuiz(),_quizStatus['consumption']!),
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
      ),
    );
  }

  Widget quizButtonWithStatus(BuildContext context, String title, Widget page, bool isCompleted) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isCompleted ? Colors.greenAccent : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
