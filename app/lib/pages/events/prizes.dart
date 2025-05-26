import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unigreen/widgets/widget_prize.dart';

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

  Future<void> userRedeemsPrize(int prizeIdField, int pointsNeeded) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      final prizeQuery = await _firestore
          .collection('rewards')
          .where('id', isEqualTo: prizeIdField)
          .limit(1)
          .get();

      if (prizeQuery.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Prize not found for id "$prizeIdField".')),
        );
        return;
      }

      final prizeDoc = prizeQuery.docs.first;
      final prizeData = prizeDoc.data();

      if (userDoc.exists && userDoc.data()?['points'] != null) {
        int currentPoints = userDoc['points'];
        int stock = prizeData['stock'] ?? 0;
        String prizeName = prizeData['title'] ?? 'Unnamed prize';

        if (currentPoints >= pointsNeeded && stock > 0) {
          int newPoints = currentPoints - pointsNeeded;

          // Update user points
          await _firestore.collection('users').doc(userId).update({
            'points': newPoints,
          });

          // Decrease root prize stock
          await _firestore.collection('rewards').doc(prizeDoc.id).update({
            'stock': stock - 1,
          });

          // Copy prize data to user subcollection
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('rewards')
              .add({
            ...prizeData,
            'redeemedAt': FieldValue.serverTimestamp(),
          });

          // Optional: log globally
          await _firestore.collection('prize_redemptions').add({
            'userId': userId,
            'prizeId': prizeIdField,
            'prizeName': prizeName,
            'pointsUsed': pointsNeeded,
            'redeemedAt': FieldValue.serverTimestamp(),
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Congratulations! You redeemed "$prizeName"!')),
          );

          // Refresh points after claiming
          loadUserPoints();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Not enough points or prize out of stock.')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error redeeming prize: $e')),
      );
      print(e);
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
          'UNI GREEN',
          style: TextStyle(
            color: Colors.greenAccent,
            fontSize: 16,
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Available Rewards',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Points: $points',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.greenAccent,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('rewards').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: Colors.greenAccent));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                          child: Text('No prizes available.',
                              style: TextStyle(color: Colors.white)));
                    }

                    return ListView(
                      children: snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final prizeId = data['id'] ?? doc.id;
                        final title = data['name'] ?? 'Unnamed';
                        final pointsNeeded = data['points'] ?? 0;

                        return Column(
                          children: [
                            PrizeWidget(
                              prizeName: title,
                              pointsNeeded: pointsNeeded,
                              currentPoints: points,
                              onClaim: (prizeName, _) {
                                userRedeemsPrize(prizeId, pointsNeeded);
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
