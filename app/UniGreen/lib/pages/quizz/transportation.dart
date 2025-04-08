import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../widgets/question.dart';

class transportation extends StatefulWidget {
  const transportation({super.key});

  @override
  State<transportation> createState() => _transportationState();
}

class _transportationState extends State<transportation> {

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you walk?',
      choices: ['Every day', '3-4 times a week', '1-2 times a week', 'Rarely'],
    ),
    Question(
      question: 'How often do you use a bicycle as a mode of transport?',
      choices: ['Every day', '3-4 times a week', '1-2 times a week', 'Rarely'],
    ),
    Question(
      question: 'How often do you take public transportation (bus, train, subway)?',
      choices: ['Everyday', 'A few times a week', 'Rarely', 'Never'],
    ),
    Question(
      question: 'How often do you travel by car?',
      choices: ['Every day', '3-4 times a week', '1-2 times a week', 'Rarely'],
    ),
    Question(
      question: 'How often do you fly by plane?',
      choices: ['Never', 'Once a year', '2-3 times a year', 'More than 3 times a year'],
    ),
    Question(
      question: 'How many vehicles do you own or use?',
      choices: ['None', '1', '2', '3 or more'],
    ),
    Question(
      question: 'What type of fuel does your vehicle use?',
      choices: ['Gasoline', 'Diesel', 'Eletric', 'Hybrid', 'Other'],
    ),
    Question(
      question: 'What is the engine displacement of your vehicle? Only answer if your vehicle is not electric. Skip if your vehicle is electric.',
      choices: ['Small car (under 1,000cc)', 'Medium car (1,000cc to 2,000cc)', 'Large car (over 2,000cc)'],
    ),
    Question(
      question: 'When you travel by car, you usually:',
      choices: ['share the ride with other people', 'drive alone'],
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
          title: const Text('Transportation', style: TextStyle(color: Colors.greenAccent)),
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