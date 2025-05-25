import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../home.dart';
import '../../../widgets/question.dart';
import 'frame.dart';

class HomeQuiz extends StatefulWidget {
  const HomeQuiz({super.key});

  @override
  State<HomeQuiz> createState() => HomeState();
}

class HomeState extends State<HomeQuiz> {

  final PageController _pageController = PageController();
  int CurrentPage = 0;
  double Progress = 0.0;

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
            'home': total,
          }, SetOptions(merge: true)); // merge keeps other fields (e.g., home, diet, etc.)

          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('home', total);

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



  List<Question> questions = [
    Question(
      question: 'How many people live in your home?',
      choices: {
        '1-2 people': 2500,
        '3-4 people': 2000,
        '5-6 people': 1500,
        '7 or more people': 1200,
      },
    ),
    Question(
      question: 'How many bedrooms does your home have?',
      choices: {
        '1-2 bedrooms': 1000,
        '3-4 bedrooms': 2000,
        '5 or more bedrooms': 3000,
      },
    ),
    Question(
      question: 'How is your home home/cooling system?/ How do you heat and cool your home?',
      choices: {
        'Gas': 1800,
        'Oil': 2500,
        'Electricity': 1600,
        'Wood': 1200,
        'Heatpump': 800,
      },
    ),
    Question(
      question: 'Do you generate any of your own energy? Select any that apply',
      choices: {
        'Solar': 400,  // Negative because it reduces carbon footprint
        'Wind': 300,
        'Hydropower': 300,
        'None': 1000,
      },
    ),
    Question(
      question: 'Is your electricity coming from renewable generation?',
      choices: {
        'Yes, 100%': 400,  // Fully renewable energy is good
        'Yes, but not at 100%': 800,
        'I don’t know': 1200,
        'No': 1500,  // High impact if not renewable
      },
    ),
    Question(
      question: 'Do you regularly turn off lights and not leave your appliances on standby?',
      choices: {
        'Yes': 300,  // Positive impact
        'No': 1000,    // Negative impact
      },
    ),
    Question(
      question: 'How warm do you keep your home in winter?',
      choices: {
        'Below 14C': 300,  // Lower temperature, lower energy use
        '14-17 C': 600,
        '18-21 C': 1000,
        'Over 21 C': 1500,  // High temperature, higher energy use
      },
    ),
    Question(
      question: 'What is your annual electricity consumption? (kWh)',
      choices: {
        'Less than 1,000 kWh': 300,
        '1,000-2,000 kWh': 600,
        '2,000-4,000 kWh': 1200,
        'More than 4,000 kWh': 2000,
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
          title: const Text('Home', style: TextStyle(color: Colors.greenAccent)),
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