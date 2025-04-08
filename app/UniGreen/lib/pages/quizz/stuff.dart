import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../widgets/question.dart';

class StuffQuiz extends StatefulWidget {
  const StuffQuiz({super.key});

  @override
  State<StuffQuiz> createState() => _stuffState();
}

class _stuffState extends State<StuffQuiz> {

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  List<Question> questions = [
    Question(
      question: 'How often do you buy new clothes?',
      choices: ['Very rarely (less than once per season)', 'A few times per season (1-3 times)', 'Frequently (1-2 times a month)', 'Almost every month (more than 2 times per month)'],
    ),
    Question(
      question: 'When you buy clothes, do you prefer:',
      choices: ['Sustainable or second-hand brands', 'Common brands, but I avoid fast fashion', 'Fast fashion (low-cost, trendy clothing)', 'I don’t care about the origin or sustainability'],
    ),
    Question(
      question: 'How do you handle broken or damaged products in your home (electronics, furniture, etc.)?',
      choices: ['I try to repair or reuse them', 'I take them for professional repairs', 'I throw them away and buy new ones', 'I’ve never had a problem with this'],
    ),
    Question(
      question: 'What is your predominant diet?',
      choices: ['I never use disposable plastics', 'I occasionally use them but try to avoid them', 'I use them frequently but try to recycle', 'I use them often, without concern'],
    ),
    Question(
      question: 'How often do you buy new electronic products?',
      choices: ['Once a year or less', 'A few times a year', 'Frequently', 'Whenever a new model is released'],
    ),
    Question(
      question: 'Do you recycle or donate old electronics, clothes, and other goods',
      choices: ['Always', 'Sometimes', 'Rarely', 'Never'],
    ),
    Question(
      question: 'How often do you repair items (appliances, furniture) instead of replacing them?',
      choices: ['Always', 'Sometimes', 'Rarely', 'Never'],
    ),
    Question(
      question: 'Do you prefer buying products with a long lifespan or disposable products?',
      choices: ['I prefer long-lasting, durable products', 'I buy whatever is cheaper', 'I  buy disposable products often', 'I don´t care about lifespan'],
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