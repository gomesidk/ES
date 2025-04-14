import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../home.dart';
import '../../widgets/question.dart';

class DietQuiz extends StatefulWidget {
  const DietQuiz({super.key});

  @override
  State<DietQuiz> createState() => _dietState();
}

class _dietState extends State<DietQuiz> {

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you consume red meat (beef, pork)?',
      choices: {
        'Every day': 5,
        '3-4 times a week': 4,
        '1-2 times a week': 3,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'Do you consume plant-based foods (vegetables, legumes, fruits) every day?',
      choices: {
        'Everyday': -5,
        'A few times a week': -3,
        'Rarely': -1,
        'Never': 0,
      },
    ),
    Question(
      question: 'Do you regularly consume organic food?',
      choices: {
        'Everyday': -5,
        'A few times a week': -3,
        'Rarely': -1,
        'Never': 0,
      },
    ),
    Question(
      question: 'What is your predominant diet?',
      choices: {
        'Vegetarian/Vegan': -10,
        'Predominantly vegetarian (occasionally meat)': -5,
        'Mixed (meat and vegetables)': 0,
        'Predominantly carnivorous (lots of red meat)': 10,
      },
    ),
    Question(
      question: 'How do you manage food waste in your home?',
      choices: {
        'I always try to reuse or compost': -5,
        'I try to use leftovers but sometimes waste food': -2,
        'I often buy more than I can consume and throw food away': 5,
        'I don’t worry much about food waste': 10,
      },
    ),
    Question(
      question: 'How often do you buy processed or packaged foods (e.g., fast food, frozen foods)?',
      choices: {
        'Every day': 5,
        '3-4 times a week': 4,
        '1-2 times a week': 3,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'Do you follow any sustainable eating practices (e.g., reducing food waste, buying local produce)?',
      choices: {
        'Everyday': -5,
        'A few times a week': -3,
        'Rarely': -1,
        'Never': 0,
      },
    ),
    Question(
      question: 'Do you consume dairy products regularly?',
      choices: {
        'Everyday': 5,
        'A few times a week': 3,
        'Rarely': 2,
        'Never': 0,
      },
    ),
  ];

  List<Map<String, int>> answers = [];

  int _calculateTotal() {
    int total = 0;
    for (var answer in answers) {
      total += answer.values.first;  // Assumes each answer has only one value
    }
    return total;
  }

  void _nextPage(Map<String, int> answer) async {
    if (_currentPage < questions.length) {
      answers.add(answer);
    }

    if (_currentPage == questions.length - 1) {
      final total = _calculateTotal(); // Calculate the sum of selected answers

      try {
        final firebaseInstance = FirebaseFirestore.instance;
        await firebaseInstance.collection('quiz').add({
          'diet': total,
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('diet', total);

        // Optional: Small delay to ensure logs are visible
        await Future.delayed(const Duration(milliseconds: 300));

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Home()),
              (Route<dynamic> route) => false,
        );

      } catch (e) {
        print("Error storing result: $e");
      }
    } else {
      setState(() {
        _currentPage++;
        _progress = _currentPage / questions.length;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldLeave = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Leave Quizz?'),
            content: const Text('Are you sure you want to leave the quiz? All progress will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Stay
                child: const Text('Cancel', style: TextStyle(color: Colors.blueGrey),),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true), // Leave
                style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent),
                child: const Text('Leave', style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        );

        return shouldLeave ?? false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF011526),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Diet', style: TextStyle(color: Colors.greenAccent)),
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
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                FractionallySizedBox(
                  widthFactor: 0.9, // 80% of the screen width
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey[200],
                    color: Colors.greenAccent,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                        _progress = (_currentPage + 1) / questions.length;
                      });
                    },
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      return QuestionPage(
                        question: questions[index].question,
                        choices: questions[index].choices,
                        onNext: _nextPage,
                        isLastQuestion: index == questions.length - 1,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
