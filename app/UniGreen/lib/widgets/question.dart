import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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