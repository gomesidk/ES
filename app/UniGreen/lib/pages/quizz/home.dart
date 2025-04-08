import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../widgets/question.dart';

class HomeQuiz extends StatefulWidget {
  const HomeQuiz({super.key});

  @override
  State<HomeQuiz> createState() => _homeState();
}

class _homeState extends State<HomeQuiz> {

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How many people live in your home?',
      choices: ['1-2 people', '3-4 people', '5-6 people', '7 or more people'],
    ),
    Question(
      question: 'How many bedrooms does your home have?',
      choices: ['1-2 bedrooms', '3-4 bedrooms', '5 or more bedrooms'],
    ),
    Question(
      question: 'How is your home home/cooling system?/ How do you heat and cool your home?',
      choices: ['Gas', 'Oil', 'Eletricity', 'Wood', 'Heatpump'],
    ),
    Question(
      question: 'Do you generate any of your own energy? Select any that apply',
      choices: ['Solar', 'Wind', 'Hydropower', 'Any'],
    ),
    Question(
      question: 'Is your electricity coming from renewable generation?',
      choices: ['Yes, 100%', 'Yes, but not at 100%', 'I don´t know', 'No'],
    ),
    Question(
      question: 'Do you regularly turn off lights and not leave your appliances on standby?',
      choices: ['Yes', 'No'],
    ),
    Question(
      question: 'How warm do you keep your home in winter?',
      choices: ['Below 14C', '14-17 C', '18-21 C', 'Over 21 C'],
    ),
    Question(
      question: 'What is your annual electricity consumption? (kWh)',
      choices: ['Less than 1,000 kWh', '1,000-2,000 kWh', '2,000-4,000 kWh', 'More than 4,000 kWh'],
    ),
  ];

  List<String> answers = [];

  void _nextPage(String answer) {
    if (_currentPage < questions.length) {
      answers.add(answer);
    }

    if (_currentPage < questions.length - 1) {
      setState(() {
        _currentPage++;
        _progress = (_currentPage + 1) / questions.length;
      });
      _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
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