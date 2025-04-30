import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../home.dart';
import '../../widgets/Activity.dart';
import 'ActivitiesMain.dart';

class Flights extends StatefulWidget {
  const Flights({super.key});

  @override
  State<Flights> createState() => FlightsState();
}

class FlightsState extends State<Flights> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  double progress = 0.0;

  List<ActivityData> activities = [
    ActivityData(question: 'How much kilometers did your flight have?', type: ActivityType.activity),
    ActivityData(question: 'How often do you walk?', type: ActivityType.question, choices: {
      'Every day': 5,
      '3-4 times a week': 3,
      '1-2 times a week': 2,
      'Rarely': 1,
    }),
    // Add more activities or questions as needed
  ];

  List<int> answers = [];

  int calculateTotal() {
    return answers.fold(0, (total, answer) => total + answer);
  }

  void nextPage(int answer) async {
    if (currentPage < activities.length) {
      answers.add(answer);
    }

    if (currentPage == activities.length - 1) {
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
            MaterialPageRoute(builder: (context) => const Home()),
                (Route<dynamic> route) => false,
          );
        } else {
          print("No user is currently signed in.");
        }
      } catch (e) {
        print("Error storing result: $e");
      }
    } else {
      setState(() {
        currentPage++;
        progress = (currentPage + 1) / activities.length;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: activities.length,
        itemBuilder: (context, index) {
          return ActivityPage(
            question: activities[index].question,
            type: activities[index].type,
            choices: activities[index].choices,
            onNext: nextPage,
            isLastQuestion: index == activities.length - 1,
          );
        },
      ),
    );
  }
}
