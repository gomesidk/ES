import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unigreen/pages/dashboard/quizz/frame.dart';
import 'activities/ActivitiesMain.dart';


class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with RouteAware {
  late SharedPreferences prefs;
  bool isLoading = true;
  bool showdaily = false;
  double CARBON = 0.0;
  String username = 'user';

  double tr = 0, dt = 0, hm = 0, cs = 0;
  late int tr_max = 62;
  late int dt_max = 35;
  late int hm_max = 33;
  late int st_max = 40;


  void _checkWelcomeDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) {
        prefs = await SharedPreferences.getInstance();

        final user = FirebaseAuth.instance.currentUser;
        final userId = user?.uid;

        bool allCategoriesCompleted = prefs.containsKey('transportation') &&
            prefs.containsKey('home') &&
            prefs.containsKey('consumption') &&
            prefs.containsKey('diet');

        bool firstTime = prefs.getBool('showdaily') ?? true;

        // Try to sync with Firestore
        if (userId != null) {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get();

          if (userDoc.exists && userDoc.data()?['showdaily'] != null) {
            firstTime = userDoc['showdaily'];
            await prefs.setBool('showdaily', firstTime); // keep local copy updated
          }
        }

        if (!allCategoriesCompleted && firstTime) {
          _showWelcomeDialog();

          // Update only if still marked as first time
          await prefs.setBool('showdaily', false);
          if (userId != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(userId)
                .set({'showdaily': true}, SetOptions(merge: true));
          }

          setState(() {
            showdaily = true;
          });
        } else if (allCategoriesCompleted) {
          setState(() {
            showdaily = false;
          });
        }
      } else {
        _checkWelcomeDialog(); // retry
      }
    });
  }

  double progress = 0.0;

  Future<void> loadCarbon() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    final firebaseInstance = FirebaseFirestore.instance;

    if (user == null) return;

    try {
      final userDocRef = firebaseInstance.collection('users').doc(user.uid);
      final quizDocRef = userDocRef.collection('quiz').doc('main');
      final activitiesCollection = userDocRef.collection('activities');

      // Fetch all documents
      final results = await Future.wait([
        userDocRef.get(), // 0
        quizDocRef.get(), // 1
        activitiesCollection.doc('transportation').get(),         // 2 -> tr
        activitiesCollection.doc('public-transportation').get(),            // 3 -> hm
        activitiesCollection.doc('food').get(),            // 4 -> dt
        activitiesCollection.doc('flights').get(),     // 5 -> cs
      ]);

      double getAverageFromEmissionField(DocumentSnapshot doc, String label) {
        final data = doc.data() as Map<String, dynamic>?;

        if (data == null) {
          print('$label: Document is null');
          return 0.0;
        }

        if (!data.containsKey('emission')) {
          print('$label: No emission field');
          return 0.0;
        }

        final emissionsList = data['emission'];
        if (emissionsList is! List) {
          print('$label: Emission is not a list: $emissionsList');
          return 0.0;
        }

        if (emissionsList.isEmpty) {
          print('$label: Emission list is empty');
          return 0.0;
        }

        final converted = emissionsList.map((e) => (e as num).toDouble()).toList();
        final sum = converted.reduce((a, b) => a + b);
        final avg = double.parse((sum / converted.length).toStringAsFixed(2));
        print('$label: Average = $avg');
        return avg;
      }

      // Declare as double
      tr = getAverageFromEmissionField(results[2], 'transportation'); // flights
      hm = getAverageFromEmissionField(results[3], 'home');    // home
      dt = getAverageFromEmissionField(results[4], 'food');    // diet
      cs = getAverageFromEmissionField(results[5], 'flights'); // consumption

      // Compute overall average (carbon score)
      final validEmissions = [tr, hm, dt, cs].where((v) => v > 0).toList();
      final averageCarbon = validEmissions.isEmpty
          ? 0.0
          : double.parse((validEmissions.reduce((a, b) => a + b) / validEmissions.length).toStringAsFixed(2));

      // Update carbon_score
      await userDocRef.set({'carbon_score': averageCarbon}, SetOptions(merge: true));

      // Count completed categories
      int completed = 0;
      if (tr != 0) completed++;
      if (cs != 0) completed++;
      if (dt != 0) completed++;
      if (hm != 0) completed++;

      setState(() {
        CARBON = averageCarbon;
        progress = completed / 4.0;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading carbon data: $e");
      setState(() {
        isLoading = false;
      });
    }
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
    loadCarbon();
    _checkWelcomeDialog();
  }

  @override
  void didPopNext() {
    super.didPopNext();
    loadCarbon();
  }

  @override
  Widget build(BuildContext context) {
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
            child: FutureBuilder(
              future: _initializePrefs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting || isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.greenAccent,
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading data'));
                }
                return ListView(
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
                        color: Theme.of(context).colorScheme.surface,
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Your Impact So Far",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  (CARBON.toString()), // Convert CARBON to a String if it's not null
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary
                                  ),
                                ),
                                Text("Kg CO2", style: TextStyle(color: Theme.of(context).colorScheme.primary.withOpacity(0.75))),
                              ],
                            ),
                          ),
                          Image.asset(
                            "assets/images/footprint.png",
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
                        color: Theme.of(context).colorScheme.surface,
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
                          activityRow(Icons.directions_car, tr.toDouble(), tr_max),  // Convert int to double
                          activityRow(Icons.home, hm.toDouble(), hm_max),  // Convert int to double
                          activityRow(Icons.shopping_cart, dt.toDouble(), dt_max),  // Convert int to double
                          activityRow(Icons.bolt, cs.toDouble(), st_max),  // Convert int to double
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // White Square to Login Daily Activities
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Activitiesmain()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Login your daily activities',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (showdaily)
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
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Complete Your Habits Quiz!',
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
                              const Text(
                                'Answer a few questions to calculate your carbon footprint',
                                style: TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: progress,
                                color: Colors.green,
                                backgroundColor: Colors.grey[300],
                                minHeight: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }


  Widget activityRow(IconData icon, double progress, int max) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(  // Wrap the progress indicator with an Expanded widget
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress/max, // Pass the progress value (between 0.0 and 1.0)
                backgroundColor: Colors.grey[300], // Color for the background of the progress bar
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.green), // Color for the filled part of the progress bar
                minHeight: 12, // Height of the progress bar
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
