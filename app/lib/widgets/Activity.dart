import 'package:flutter/material.dart';

class ActivityData {
  final String question; // The question or description
  final ActivityType type; // Type of activity (question or activity)
  final Map<String, int>? choices; // Choices if it's a question (multiple choice)

  ActivityData({
    required this.question,
    required this.type,
    this.choices,
  });
}

enum ActivityType { question, activity }


class ActivityPage extends StatefulWidget {
  final String question;
  final ActivityType type;
  final Map<String, int>? choices; // Choices for questions
  final Function(int) onNext;
  final bool isLastQuestion;

  const ActivityPage({
    super.key,
    required this.question,
    required this.type,
    this.choices,
    required this.onNext,
    required this.isLastQuestion,
  });

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final TextEditingController _controller = TextEditingController();
  int? userAnswer;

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
            if (widget.type == ActivityType.question)
              ...widget.choices!.entries.map((entry) {
                return InkWell(
                  onTap: () {
                    setState(() {
                      userAnswer = entry.value;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      children: [
                        Checkbox(
                          value: userAnswer == entry.value,
                          onChanged: (_) {
                            setState(() {
                              userAnswer = entry.value;
                            });
                          },
                          checkColor: Colors.black,
                          fillColor: MaterialStateProperty.all<Color>(Colors.white),
                          side: const BorderSide(color: Colors.black),
                        ),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            if (widget.type == ActivityType.activity)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Enter your answer (e.g., kilometers)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      userAnswer = int.tryParse(value);
                    });
                  },
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                      const Color(0xFF011526)),
                  foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
                  padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(vertical: 16)),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                onPressed: userAnswer == null
                    ? null
                    : () {
                  widget.onNext(userAnswer!);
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
