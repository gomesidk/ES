import 'package:flutter/material.dart';

class Question {
  final String question;
  final List<String> choices;

  Question({required this.question, required this.choices});
}

class QuestionPage extends StatefulWidget {
  final String question;
  final List<String> choices;
  final Function(String) onNext;

  const QuestionPage({
    super.key,
    required this.question,
    required this.choices,
    required this.onNext,
  });

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  String? selectedChoice;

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
          ...widget.choices.map((choice) {
            final isSelected = choice == selectedChoice;

            return InkWell(
              onTap: () {
                setState(() {
                  selectedChoice = choice;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: isSelected,
                          onChanged: (_) {
                            setState(() {
                              selectedChoice = choice;
                            });
                          },
                          checkColor: Colors.black, // Color of the check (tick) icon inside
                          fillColor: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.white; // Background color when selected (white)
                            }
                          }),
                          side: const BorderSide(color: Colors.white), // Border color (white)
                        ),
                        Text(
                          choice,
                          style: const TextStyle(color: Colors.white), // Text color (white)
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.8, // fixed typo: 080 -> 0.8
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) {
                    return const Color(0xFF011526);
                  },
                ),
                foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
                padding: WidgetStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(vertical: 16),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onPressed: selectedChoice == null ? null : () => widget.onNext(selectedChoice!),
              child: const Text("Next Question"),
            ),
          ),
        ],
      ),
    );
  }
}
