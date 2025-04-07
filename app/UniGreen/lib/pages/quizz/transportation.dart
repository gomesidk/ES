import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
      question: 'What is your favorite color?',
      choices: ['Red', 'Blue', 'Green', 'Yellow'],
    ),
    Question(
      question: 'What is your favorite animal?',
      choices: ['Dog', 'Cat', 'Bird', 'Fish'],
    ),
    Question(
      question: 'What is your favorite season?',
      choices: ['Spring', 'Summer', 'Fall', 'Winter'],
    ),
    Question(
      question: 'What is your favorite food?',
      choices: ['Pizza', 'Burger', 'Pasta', 'Sushi'],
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Form'),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.grey[200],
            color: Colors.blue,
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Question {
  final String question;
  final List<String> choices;

  Question({required this.question, required this.choices});
}

class QuestionPage extends StatelessWidget {
  final String question;
  final List<String> choices;
  final Function(String) onNext;

  const QuestionPage({super.key, required this.question, required this.choices, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(question, style: const TextStyle(fontSize: 24), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ...choices.map((choice) {
            return ElevatedButton(
              onPressed: () {
                onNext(choice); // Send the selected choice to the parent widget
              },
              child: Text(choice),
            );
          }),
        ],
      ),
    );
  }
}