import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../home.dart';
import '../../widgets/question.dart';

class HomeQuiz extends StatefulWidget {
  const HomeQuiz({super.key});

  @override
  State<HomeQuiz> createState() => HomeState();
}

class HomeState extends State<HomeQuiz> {

  final PageController _pageController = PageController();
  int CurrentPage = 0;
  double Progress = 0.0;

  Future<void> NextPage(Map<String, int> answer) async {
    if (CurrentPage < questions.length) {
      answers.add(answer);  // Add answer if we're not on the last question yet
    }

    if (CurrentPage == questions.length - 1) {
      final total = CalculateTotal();  // Calculate the sum of selected answers

      try {
        final firebaseInstance = FirebaseFirestore.instance;
        await firebaseInstance.collection('quiz').add({
          'home': total,
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('home', total);

        // Optional: Small delay to ensure logs are visible
        await Future.delayed(const Duration(milliseconds: 300));

        // Navigate to the Home page
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Home()),
              (Route<dynamic> route) => false,
        );
      } catch (e) {
        print("Error storing result: $e");
      }

    } else {
      // Avoid calling setState() if widget is not mounted
      if (!mounted) return;

      setState(() {
        CurrentPage++;
        Progress = CurrentPage / questions.length;
      });

      // Move to the next page in the quiz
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
        '1-2 people': 1,
        '3-4 people': 2,
        '5-6 people': 3,
        '7 or more people': 4,
      },
    ),
    Question(
      question: 'How many bedrooms does your home have?',
      choices: {
        '1-2 bedrooms': 1,
        '3-4 bedrooms': 2,
        '5 or more bedrooms': 3,
      },
    ),
    Question(
      question: 'How is your home home/cooling system?/ How do you heat and cool your home?',
      choices: {
        'Gas': 3,
        'Oil': 4,
        'Electricity': 2,
        'Wood': 5,
        'Heatpump': 1,
      },
    ),
    Question(
      question: 'Do you generate any of your own energy? Select any that apply',
      choices: {
        'Solar': -5,  // Negative because it reduces carbon footprint
        'Wind': -4,
        'Hydropower': -3,
        'Any': -2,
      },
    ),
    Question(
      question: 'Is your electricity coming from renewable generation?',
      choices: {
        'Yes, 100%': -5,  // Fully renewable energy is good
        'Yes, but not at 100%': -3,
        'I don’t know': 0,
        'No': 5,  // High impact if not renewable
      },
    ),
    Question(
      question: 'Do you regularly turn off lights and not leave your appliances on standby?',
      choices: {
        'Yes': -5,  // Positive impact
        'No': 5,    // Negative impact
      },
    ),
    Question(
      question: 'How warm do you keep your home in winter?',
      choices: {
        'Below 14C': 1,  // Lower temperature, lower energy use
        '14-17 C': 2,
        '18-21 C': 3,
        'Over 21 C': 4,  // High temperature, higher energy use
      },
    ),
    Question(
      question: 'What is your annual electricity consumption? (kWh)',
      choices: {
        'Less than 1,000 kWh': 1,
        '1,000-2,000 kWh': 2,
        '2,000-4,000 kWh': 3,
        'More than 4,000 kWh': 4,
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