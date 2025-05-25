import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../home.dart';
import '../../../widgets/question.dart';
import 'frame.dart';

class ConsumptionQuiz extends StatefulWidget {
  const ConsumptionQuiz({super.key});

  @override
  State<ConsumptionQuiz> createState() => consumptionState();
}

class consumptionState extends State<ConsumptionQuiz> {

  final PageController _pageController = PageController();
  int CurrentPage = 0;
  double Progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you buy new clothes?',
      choices: {
        'Very rarely (less than once per season)': 100,
        'A few times per season (1-3 times)': 250,
        'Frequently (1-2 times a month)': 400,
        'Almost every month (more than 2 times per month)': 600,
      },
    ),
    Question(
      question: 'When you buy clothes, do you prefer:',
      choices: {
        'Sustainable or second-hand brands': 50,  // Negative value for sustainability
        'Common brands, but I avoid fast fashion': 150,
        'Fast fashion (low-cost, trendy clothing)': 400,
        'I don’t care about the origin or sustainability': 500,
      },
    ),
    Question(
      question: 'How do you handle broken or damaged products in your home (electronics, furniture, etc.)?',
      choices: {
        'I try to repair or reuse them': 50,  // Positive impact
        'I take them for professional repairs': 100,
        'I throw them away and buy new ones': 400,
        'I’ve never had a problem with this': 200,
      },
    ),
    Question(
      question: 'How do you handle broken or damaged products in your home (electronics, furniture, etc.)?',
      choices: {
        'I try to repair or reuse them': 50,  // Positive impact
        'I take them for professional repairs': 100,
        'I throw them away and buy new ones': 400,
        'I’ve never had a problem with this': 200,
      },
    ),
    Question(
      question: 'How often do you buy new electronic products?',
      choices: {
        'Once a year or less': 150,
        'A few times a year': 300,
        'Frequently': 500,
        'Whenever a new model is released': 700,
      },
    ),
    Question(
      question: 'Do you recycle or donate old electronics, clothes, and other goods',
      choices: {
        'Always': 50,
        'Sometimes': 150,
        'Rarely': 400,
        'Never': 500,
      },
    ),
    Question(
      question: 'How often do you repair items (appliances, furniture) instead of replacing them?',
      choices: {
        'Always': 50,  // Positive impact
        'Sometimes': 150,
        'Rarely': 400,
        'Never': 500,
      },
    ),
    Question(
      question: 'Do you prefer buying products with a long lifespan or disposable products?',
      choices: {
        'I prefer long-lasting, durable products': 100,  // Positive for sustainability
        'I buy whatever is cheaper': 300,
        'I buy disposable products often': 500,
        'I don’t care about lifespan': 400,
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
            'consumption': total,
          }, SetOptions(merge: true)); // merge keeps other fields (e.g., home, diet, etc.)


          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('consumption', total);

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
          title: const Text('Stuff', style: TextStyle(color: Colors.greenAccent)),
          iconTheme: const IconThemeData(color: Colors.greenAccent),
        ),
        body: Container(          decoration: const BoxDecoration(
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