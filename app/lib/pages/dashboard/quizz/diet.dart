import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../home.dart';
import '../../../widgets/question.dart';
import 'frame.dart';

class DietQuiz extends StatefulWidget {
  const DietQuiz({super.key});

  @override
  State<DietQuiz> createState() => DietState();
}

class DietState extends State<DietQuiz> {

  final PageController _pageController = PageController();
  int CurrentPage = 0;
  double Progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you consume red meat (beef, pork)?',
      choices: {
        'Everyday': 1500,
        '3-4 times a week': 800,
        '1-2 times a week': 400,
        'Rarely': 0,
      },
    ),
    Question(
      question: 'Do you consume plant-based foods (vegetables, legumes, fruits) every day?',
      choices: {
        'Everyday': 0,
        'A few times a week': 100,
        'Rarely': 300,
        'Never': 500,
      },
    ),
    Question(
      question: 'Do you regularly consume organic food?',
      choices: {
        'Everyday': 100,
        'A few times a week': 150,
        'Rarely': 200,
        'Never': 300,
      },
    ),
    Question(
      question: 'What is your predominant diet?',
      choices: {
        'Vegetarian/Vegan': 0,
        'Predominantly vegetarian (occasionally meat)': 600,
        'Mixed (meat and vegetables)': 1200,
        'Predominantly carnivorous (lots of red meat)': 2000,
      },
    ),
    Question(
      question: 'How do you manage food waste in your home?',
      choices: {
        'I always try to reuse or compost': 100,
        'I try to use leftovers but sometimes waste food': 200,
        'I often buy more than I can consume and throw food away': 300,
        'I don’t worry much about food waste': 500,
      },
    ),
    Question(
      question: 'How often do you buy processed or packaged foods (e.g., fast food, frozen foods)?',
      choices: {
        'Every day': 800,
        '3-4 times a week': 400,
        '1-2 times a week': 200,
        'Rarely': 0,
      },
    ),
    Question(
      question: 'Do you follow any sustainable eating practices (e.g., reducing food waste, buying local produce)?',
      choices: {
        'Everyday': 100,
        'A few times a week': 200,
        'Rarely': 300,
        'Never': 400,
      },
    ),
    Question(
      question: 'Do you consume dairy products regularly?',
      choices: {
        'Everyday': 700,
        'A few times a week': 400,
        'Rarely': 100,
        'Never': 0,
      },
    ),
  ];

  List<Map<String, int>> answers = [];

  int CalculateTotal() {
    int total = 0;
    for (var answer in answers) {
      total += answer.values.first;  // Assumes each answer has only one value
    }
    return total;
  }

  void NextPage(Map<String, int> answer) async {
    if (CurrentPage < questions.length) {
      answers.add(answer);
    }

    if (CurrentPage == questions.length - 1) {
      final total = CalculateTotal(); // Calculate the sum of selected answers

      try {
        final firebaseInstance = FirebaseFirestore.instance;
        final user = FirebaseAuth.instance.currentUser;

        if (user != null) {
          final uid = user.uid;

          await firebaseInstance
              .collection('users')
              .doc(uid)
              .collection('activities')
              .doc('main') // <--- your chosen or previously created doc ID
              .set({
            'diet': total,
          }, SetOptions(merge: true)); // merge keeps other fields (e.g., home, diet, etc.)


          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('diet', total);

          await Future.delayed(const Duration(milliseconds: 300));

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const Home()),
                (Route<dynamic> route) => false,
          );

          // Push Frame after Home is built
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const QuizFrame()),
            );
          });
        } else {
          print("No user is currently signed in.");
        }
      } catch (e) {
        print("Error storing result: $e");
      }
    } else {
      setState(() {
        CurrentPage++;
        Progress = CurrentPage / questions.length;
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
            title: const Text('Leave Quiz?'),
            content: const Text('Are you sure you want to leave the quiz? All progress will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Stay
                child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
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
                    value: Progress,
                    backgroundColor: Colors.grey[200],
                    color: Colors.greenAccent,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        CurrentPage = index;
                        Progress = (CurrentPage + 1) / questions.length;
                      });
                    },
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      return QuestionPage(
                        question: questions[index].question,
                        choices: questions[index].choices,
                        onNext: NextPage,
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
