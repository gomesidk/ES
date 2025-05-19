import 'package:flutter/material.dart';
import '../../widgets/widget_prize.dart';  // Your PrizeWidget import

class Prizes extends StatelessWidget {
  const Prizes({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          children: const [
            PrizeWidget(
              prizeName: "Passe Geral Queima",
              pointsNeeded: 2000,
              currentPoints: 200,
            ),
            SizedBox(height: 16),
            PrizeWidget(
              prizeName: "Almoço Grátis na Cantina",
              pointsNeeded: 500,
              currentPoints: 200,
            ),
          ],
        ),

      ),
    );
  }
}
