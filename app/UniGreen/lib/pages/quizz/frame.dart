import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'transportation.dart';
import 'home.dart';
import 'diet.dart';
import 'stuff.dart';

class QuizFrame extends StatelessWidget {
  const QuizFrame({Key? key}) : super(key: key);

  Future<void> _handleCompleteQuiz(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    bool allCategoriesCompleted = prefs.containsKey('transportation') &&
        prefs.containsKey('home') &&
        prefs.containsKey('stuff') &&
        prefs.containsKey('diet');

    if (allCategoriesCompleted) {
      // Optionally, set isFirstTimeUser to false
      await prefs.setBool('isFirstTimeUser', false);

      // Pop all routes until root (main)
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      // Show a message if some quizzes are incomplete
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all quizzes before proceeding."),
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
                      quizButton(context, 'Transportation', const Transportation()),
                      quizButton(context, 'Home Activity', const HomeQuiz()),
                      quizButton(context, 'Diet', const DietQuiz()),
                      quizButton(context, 'Stuff', const StuffQuiz()),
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
