import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../home.dart';
import '../../widgets/question.dart';

class Transportation extends StatefulWidget {
  const Transportation({super.key});

  @override
  State<Transportation> createState() => _TransportationState();
}

class _TransportationState extends State<Transportation> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you walk?',
      choices: {
        'Every day': 5,
        '3-4 times a week': 3,
        '1-2 times a week': 2,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'How often do you use a bicycle as a mode of transport?',
      choices: {
        'Every day': 5,
        '3-4 times a week': 3,
        '1-2 times a week': 2,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'How often do you take public transportation (bus, train, subway)?',
      choices: {
        'Everyday': 5,
        'A few times a week': 4,
        'Rarely': 2,
        'Never': 0,
      },
    ),
    Question(
      question: 'How often do you travel by car?',
      choices: {
        'Every day': 10,
        '3-4 times a week': 7,
        '1-2 times a week': 4,
        'Rarely': 2,
      },
    ),
    Question(
      question: 'How often do you fly by plane?',
      choices: {
        'Never': 0,
        'Once a year': 2,
        '2-3 times a year': 5,
        'More than 3 times a year': 10,
      },
    ),
    Question(
      question: 'How many vehicles do you own or use?',
      choices: {
        'None': 0,
        '1': 2,
        '2': 4,
        '3 or more': 6,
      },
    ),
    Question(
      question: 'What type of fuel does your vehicle use?',
      choices: {
        'Gasoline': 6,
        'Diesel': 7,
        'Electric': 0,
        'Hybrid': 3,
        'Other': 5,
      },
    ),
    Question(
      question: 'What is the engine displacement of your vehicle? Only answer if your vehicle is not electric. Skip if your vehicle is electric.',
      choices: {
        'Small car (under 1,000cc)': 3,
        'Medium car (1,000cc to 2,000cc)': 5,
        'Large car (over 2,000cc)': 8,
      },
    ),
    Question(
      question: 'When you travel by car, you usually:',
      choices: {
        'share the ride with other people': 3,
        'drive alone': 6,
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
          'transportation': total,
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('transportation', total);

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
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
                child: const Text('Cancel', style: TextStyle(color: Colors.blueGrey)),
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
          title: const Text('Transportation', style: TextStyle(color: Colors.greenAccent)),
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