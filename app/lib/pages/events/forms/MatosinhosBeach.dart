import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/Activity.dart';
import '../events.dart';

class MatosinhosBeach extends StatefulWidget {
  const MatosinhosBeach({super.key});

  @override
  State<MatosinhosBeach> createState() => MatosinhosBeachState();
}

class MatosinhosBeachState extends State<MatosinhosBeach> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  double progress = 0.0;

  List<ActivityData> activities = [
    ActivityData(question: 'What is your name?', type: ActivityType.activity),
    ActivityData(question: 'What is your student number?', type: ActivityType.activity),
    ActivityData(question: 'What course are you in?', type: ActivityType.activity),
    ActivityData(question: 'What year were you born?', type: ActivityType.activity),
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
            MaterialPageRoute(builder: (context) => const Events()),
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
    return WillPopScope(
      onWillPop: () async {
        final shouldLeave = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Leave Quiz?'),
            content: const Text('Are you sure you want to leave the quiz? All progress will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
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
        body: Container(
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
                FractionallySizedBox(
                  widthFactor: 0.9,
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[200],
                    color: Colors.greenAccent,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                        progress = (currentPage + 1) / activities.length;
                      });
                    },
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
