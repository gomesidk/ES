import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unigreen/widgets/widget_prize.dart'; // Your PrizeWidget import

class Prizes extends StatefulWidget {
  const Prizes({Key? key}) : super(key: key);

  @override
  _PrizesState createState() => _PrizesState();
}

class _PrizesState extends State<Prizes> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int points = 0;
  bool isLoading = true;

  // Initialize points and load user data
  @override
  void initState() {
    super.initState();
    loadUserPoints();
  }

  Future<void> loadUserPoints() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      setState(() {
        points = 0;
        isLoading = false;
      });
      return;
    }
    final userDoc = await _firestore.collection('users').doc(userId).get();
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

  // Function to redeem prize
  Future<void> userRedeemsPrize(String prizeName, int pointsNeeded) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final prizeDoc = await _firestore.collection('prizes').doc(prizeName).get();

      if (userDoc.exists && userDoc.data()?['points'] != null) {
        int currentPoints = userDoc['points'];
        int stock = prizeDoc['stock'];

        if (currentPoints >= pointsNeeded && stock > 0) {
          int newPoints = currentPoints - pointsNeeded;

          // Update user's points in Firestore
          await _firestore.collection('users').doc(userId).update({
            'points': newPoints,
          });

          // Log the prize redemption
          await _firestore.collection('prize_redemptions').add({
            'userId': userId,
            'prizeName': prizeName,
            'pointsUsed': pointsNeeded,
            'redeemedAt': FieldValue.serverTimestamp(),
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Congratulations! You redeemed the $prizeName prize.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('You don\'t have enough points for this prize or this prize is out of stock')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error redeeming prize: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.greenAccent)),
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
              onClaim: (prizeName, pointsNeeded) {
                userRedeemsPrize(prizeName, pointsNeeded);
              },
            ),
            const SizedBox(height: 16),
            PrizeWidget(
              prizeName: "Almoço Grátis na Cantina",
              pointsNeeded: 500,
              currentPoints: points,
              onClaim: (prizeName, pointsNeeded) {
                userRedeemsPrize(prizeName, pointsNeeded);
              },
            ),
          ],
        ),
      ),
    );
  }
}
