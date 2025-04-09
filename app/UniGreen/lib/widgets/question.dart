import 'package:flutter/material.dart';

class Question {
  final String question;
  final Map<String, int> choices; // A map of choice to associated value

  Question({required this.question, required this.choices});
}

class QuestionPage extends StatefulWidget {
  final String question;
  final Map<String, int> choices; // A map of choice to associated value
  final Function(Map<String, int>) onNext;
  final bool isLastQuestion;

  const QuestionPage({
    super.key,
    required this.question,
    required this.choices,
    required this.onNext,
    required this.isLastQuestion,
  });

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  Map<String, int>? selectedChoice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.question,
            style: const TextStyle(fontSize: 24, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Iterate over the map keys to get the choices
          ...widget.choices.entries.map((entry) {
            final choice = entry.key; // Choice label
            final isSelected = choice == selectedChoice; // Check if it's selected

            return InkWell(
              onTap: () {
                setState(() {
                  selectedChoice = choice as Map<String, int>?; // Update selected choice
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) {
                        setState(() {
                          selectedChoice = choice as Map<String, int>?; // Update selected choice
                        });
                      },
                      checkColor: Colors.black,
                      fillColor: MaterialStateProperty.all(Colors.white),
                      side: const BorderSide(color: Colors.white),
                    ),
                    Expanded( // Wrap Text in Expanded to handle overflow
                      child: Text(
                        choice,
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis, // Ensure text truncates if too long
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 20),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(const Color(0xFF011526)),
                foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
                padding: MaterialStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(vertical: 16),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onPressed: selectedChoice == null
                  ? null
                  : () {
                if (widget.isLastQuestion) {
                  Navigator.pop(context); // Finish quiz, navigate back
                } else {
                  widget.onNext(selectedChoice!); // Pass the selected choice to the onNext function
                }
              },
              child: Text(widget.isLastQuestion ? "Finish Quiz" : "Next Question"),
            ),
          ),
        ],
      ),
    );
  }
}
