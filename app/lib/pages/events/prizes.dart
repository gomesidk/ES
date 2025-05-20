import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../widgets/widget_prize.dart';  // Your PrizeWidget import

class Prizes extends StatefulWidget {
  const Prizes({Key? key}) : super(key: key);
  @override
  _PrizesState createState() => _PrizesState();
}

class _PrizesState extends State<Prizes> {
  final user = FirebaseAuth.instance.currentUser;
  final firebaseInstance = FirebaseFirestore.instance;

  int points = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserPoints();
  }

  Future<void> loadUserPoints() async {
    final userId = user?.uid;
    if (userId == null) {
      setState(() {
        points = 0;
        isLoading = false;
      });
      return;
    }
    final userDoc = await firebaseInstance.collection('users').doc(userId).get();
    if (userDoc.exists && userDoc.data()?['points'] != null) {
      setState(() {
        points = userDoc['points'];
        isLoading = false;
      });
    } else {
      setState(() {
        points = 0;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.greenAccent),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF011526),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Prizes',
          style: TextStyle(
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PrizeWidget(
              prizeName: "Passe Geral Queima",
              pointsNeeded: 2000,
              currentPoints: points,
            ),
            const SizedBox(height: 16),
            PrizeWidget(
              prizeName: "Almoço Grátis na Cantina",
              pointsNeeded: 500,
              currentPoints: points,
            ),
          ],
        ),
      ),
    );
  }
}

