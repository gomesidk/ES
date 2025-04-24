import 'package:flutter/material.dart';

class Question {
  final String question;
  final Map<String, int> choices; // A map of choice to associated value

  Question({required this.question, required this.choices});
}

class QuestionPage extends StatefulWidget {
  final String question;
  final Map<String, int> choices;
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
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20), // Rounded corners
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0),
              child: Text(
                widget.question,
                style: const TextStyle(fontSize: 24, color: Colors.black),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            ...widget.choices.entries.map((entry) {
              final choice = entry.key;
              final isSelected = selectedChoice?.containsKey(choice) ?? false;

              return InkWell(
                onTap: () {
                  setState(() {
                    selectedChoice = {choice: entry.value};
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
                            selectedChoice = {choice: entry.value};
                          });
                        },
                        checkColor: Colors.black,
                        fillColor: WidgetStateProperty.all<Color>(Colors.white),
                        side: const BorderSide(color: Colors.black),
                      ),
                      Expanded(
                        child: Text(
                          choice,
                          style: const TextStyle(color: Colors.black),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery
                  .of(context)
                  .size
                  .width * 0.8,
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                      const Color(0xFF011526)),
                  foregroundColor: MaterialStateProperty.all<Color>(
                      Colors.white),
                  padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(vertical: 16)),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                onPressed: selectedChoice == null
                    ? null
                    : () {
                  widget.onNext(selectedChoice!);
                },
                child: Text(
                    widget.isLastQuestion ? "Finish Quiz" : "Next Question"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}