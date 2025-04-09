import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unigreen/pages/quizz/frame.dart';


class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with RouteAware {
  late SharedPreferences prefs;
  bool showdaily = false;
  String username = 'user';

  //Todo: When Quizz is completed and only then trun the isfirsttime variable into false. That way dialog will only stop showing after completion

  void _checkWelcomeDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) {
        prefs = await SharedPreferences.getInstance();
        bool isFirstTime = prefs.getBool('isFirstTimeUser') ?? true;
        setState(() {
          showdaily = true;
        });

        if (isFirstTime) {
          _showWelcomeDialog();
        };
      } else {
        _checkWelcomeDialog(); // Retry on next frame
      }
    });
  }

  Future<void> loadInfo() async {
    prefs = await SharedPreferences.getInstance();
    final storedName = prefs.getString('username');

    if (storedName != null && storedName != 'user') {
      setState(() {
        username = storedName;
      });
      return;
    }

    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return;
    }

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final fetchedName = userDoc['display_name'] ?? 'user';

        setState(() {
          username = fetchedName;
        });

        await prefs.setString('username', fetchedName);
      }
    } catch (e) {
      print("Error fetching Firestore user: $e");
    }
  }

  Future<void> _initializePrefs() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    loadInfo();
    _checkWelcomeDialog();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializePrefs(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Error loading data'));
        }

        return Scaffold(
          backgroundColor: const Color(0xFF011526),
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
                padding: const EdgeInsets.all(16.0),
                child: ListView(
                  children: [
                    const Text(
                      "UNI GREEN",
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Welcome $username",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Impact Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Your Impact So Far",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  "13,1",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text("Kg CO2"),
                              ],
                            ),
                          ),
                          Image.asset(
                            "assets/images/footprint.jpg",
                            width: 80,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Activities Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Activities",
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          activityRow(Icons.directions_car),
                          activityRow(Icons.home),
                          activityRow(Icons.shopping_cart),
                          activityRow(Icons.bolt),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if(showdaily)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuizFrame()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Daily Quiz",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Text(
                                "Complete the daily quiz to keep track",
                                style: TextStyle(fontSize: 14),
                              ),
                              SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: 0.5,
                                color: Colors.green,
                                backgroundColor: Colors.white,
                                minHeight: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget activityRow(IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWelcomeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Complete Your Habits Quiz!'),
          content: const Text('Answer a few questions to calculate your carbon footprint'),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.black),
              child: const Text('Later'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black, backgroundColor: Colors.greenAccent,
              ),
              child: const Text("Take Quiz"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizFrame()),
                );
              },
            )
          ],
        );
      },
    );
  }
}
