import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import '../../../widgets/question.dart';
import 'frame.dart';

class Transportation extends StatefulWidget {
  const Transportation({super.key});

  @override
  State<Transportation> createState() => TransportationState();
}

class TransportationState extends State<Transportation> {
  final PageController _pageController = PageController();
  int CurrentPage = 0;
  double Progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you walk?',
      choices: {
        'Every day': 0,
        '3-4 times a week': 0,
        '1-2 times a week': 0,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'How often do you use a bicycle as a mode of transport?',
      choices: {
        'Every day': 0,
        '3-4 times a week': 0,
        '1-2 times a week': 0,
        'Rarely': 1,
      },
    ),
    Question(
      question: 'How often do you take public transportation (bus, train, subway)?',
      choices: {
        'Everyday': 600,
        'A few times a week': 300,
        'Rarely': 100,
        'Never': 0,
      },
    ),
    Question(
      question: 'How often do you travel by car?',
      choices: {
        'Everyday': 2500,
        '3-4 times a week':1600,
        '1-2 times a week': 800,
        'Rarely': 300,
      },
    ),
    Question(
      question: 'How often do you fly by plane?',
      choices: {
        'Never': 0,
        'Once a year': 500,
        '2-3 times a year': 1200,
        'More than 3 times a year': 2000,
      },
    ),
    Question(
      question: 'How many vehicles do you own or use?',
      choices: {
        'None': 0,
        '1': 300,
        '2': 700,
        '3 or more': 1000,
      },
    ),
    Question(
      question: 'What type of fuel does your vehicle use?',
      choices: {
        'Gasoline': 1800,
        'Diesel': 2000,
        'Electric': 200,
        'Hybrid': 700,
        'Other': 1000,
      },
    ),
    Question(
      question: 'What is the engine displacement of your vehicle? Only answer if your vehicle is not electric. Skip if your vehicle is electric.',
      choices: {
        'Small car (under 1,000cc)': 800,
        'Medium car (1,000cc to 2,000cc)': 1200,
        'Large car (over 2,000cc)': 1800,
      },
    ),
    Question(
      question: 'When you travel by car, you usually:',
      choices: {
        'share the ride with other people': 200,
        'drive alone': 400,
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
      final total = CalculateTotal();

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
            'transportation': total,
          }, SetOptions(merge: true)); // merge keeps other fields (e.g., home, diet, etc.)


          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('transportation', total);

          await Future.delayed(const Duration(milliseconds: 300));

          // Go to Home and clear stack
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