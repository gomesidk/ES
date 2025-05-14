import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/Activity.dart';
import 'ActivitiesMain.dart';

class Flights extends StatefulWidget {
  const Flights({super.key});

  @override
  State<Flights> createState() => FlightsState();
}
//hufir
class FlightsState extends State<Flights> {
  List<ActivityData> activities = [
    ActivityData(question: 'How much kilometers did your flight have?', type: ActivityType.activity),
    ActivityData(question: 'What type of seats did you have?', type: ActivityType.question, choices: {
      'Economical': 5,
      'First class': 3,
      'Private airplane': 2,
    }),
    // Add more activities or questions as needed
  ];

  List<int> answers = [];

  int calculateTotal() {
    return answers.fold(0, (total, answer) => total + answer);
  }

  Future<void> _handleCompleteQuiz(BuildContext context) async {
    if (answers.length < activities.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please answer all questions before proceeding."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final total = calculateTotal();

    try {
      final firebaseInstance = FirebaseFirestore.instance;
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        await firebaseInstance
            .collection('users')
            .doc(uid)
            .collection('quiz')
            .doc('main') // your chosen or previously created doc ID
            .set({
          'transportation': total,
        }, SetOptions(merge: true));

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('transportation', total);

        await Future.delayed(const Duration(milliseconds: 300));

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Activitiesmain()),
              (Route<dynamic> route) => false,
        );
      } else {
        print("No user is currently signed in.");
      }
    } catch (e) {
      print("Error storing result: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF011526),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Flights', style: TextStyle(color: Colors.greenAccent)),
        iconTheme: const IconThemeData(color: Colors.greenAccent),
      ),
      body: SafeArea(
        child: Container(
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
                Text(
                  "Daily Quizzes",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      return ActivityQuestionWidget(
                        question: activities[index].question,
                        type: activities[index].type,
                        choices: activities[index].choices,
                        onAnswerSelected: (answer) {
                          setState(() {
                            if (answers.length > index) {
                              answers[index] = answer;
                            } else {
                              answers.add(answer);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _handleCompleteQuiz(context),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black, backgroundColor: Colors.greenAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Complete Quiz"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActivityQuestionWidget extends StatefulWidget {
  final String question;
  final ActivityType type;
  final Map<String, int>? choices;
  final Function(int) onAnswerSelected;

  const ActivityQuestionWidget({
    super.key,
    required this.question,
    required this.type,
    this.choices,
    required this.onAnswerSelected,
  });

  @override
  _ActivityQuestionWidgetState createState() => _ActivityQuestionWidgetState();
}

class _ActivityQuestionWidgetState extends State<ActivityQuestionWidget> {
  bool isExpanded = false; // Track if the question is expanded or not

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              widget.question,
              style: const TextStyle(fontSize: 18, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text('Select Answer'),
              trailing: Icon(
                isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                color: Colors.black,
              ),
              onExpansionChanged: (expanded) {
                setState(() {
                  isExpanded = expanded;
                });
              },
              children: widget.type == ActivityType.question
                  ? widget.choices!.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    title: Text(entry.key),
                    leading: Radio<int>(
                      value: entry.value,
                      groupValue: null,
                      onChanged: (value) {
                        if (value != null) {
                          widget.onAnswerSelected(value);
                        }
                      },
                    ),
                  ),
                );
              }).toList()
                  : [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Enter your answer (e.g., kilometers)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (value) {
                      final parsedAnswer = int.tryParse(value);
                      if (parsedAnswer != null) {
                        widget.onAnswerSelected(parsedAnswer);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
